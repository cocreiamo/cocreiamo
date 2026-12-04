"""The task that writes the inputs for adopting the pipeline's two edge tokens.

It runs as a process from a copy of `mise-tasks/`, against stand-ins for the platform (`curl`
answers with recorded answers by path) and for `sops` (it keeps what is set). No network, no
real credential: every identifier and credential is built at run time.
"""

import json
import secrets
import subprocess

import pytest
from standins import StandIns
from test_pipeline_tasks import ROOT, Tree

PLAN_NAME = "the pipeline reads the edge platform"
APPLY_NAME = "the pipeline changes the edge platform"


def hex32():
    return secrets.token_hex(16)


def group(name):
    return {"id": secrets.token_hex(16), "name": name}


class World:
    """One account with the two tokens, as the platform would answer."""

    def __init__(self, tree):
        self.tree = tree
        self.account = hex32()
        self.credential = "c" + secrets.token_hex(8)
        self.whole = {f"com.cloudflare.api.account.{self.account}": "*"}
        self.declared = json.loads(
            (ROOT / "bootstrap/pipeline-permissions.json").read_text()
        )
        self.zone = {f"com.cloudflare.api.account.zone.{hex32()}": "*"}
        self.tokens = {
            "plan": {"id": hex32(), "name": PLAN_NAME},
            "apply": {"id": hex32(), "name": APPLY_NAME},
        }
        self.tree.write(
            "bootstrap/pipeline-permissions.json", json.dumps(self.declared)
        )
        self.tree.write("bootstrap/inputs.enc.yaml", "sealed")
        self.tree.write(
            "modules/platform-contract/contract.json",
            json.dumps({"account_id": self.account}),
        )
        self.tree.write("secrets/plan.enc.yaml", "sealed")
        # Each token holds every declared permission of the account, as the platform names them.
        self.groups = {
            role: [group(n) for n in names] for role, names in self.declared.items()
        }
        for role in ("plan", "apply"):
            self.tokens[role]["policies"] = [
                {
                    "effect": "allow",
                    "resources": self.whole,
                    "permission_groups": list(self.groups[role]),
                }
            ]

    def install(self, refuse=False, extra_tokens=()):
        stand = self.tree.stand
        listing = [{"id": t["id"], "name": t["name"]} for t in self.tokens.values()]
        listing += list(extra_tokens)
        stand.file(
            "list.json",
            json.dumps(
                {
                    "success": True,
                    "result": listing,
                    "result_info": {"total_count": len(listing)},
                }
            ),
        )
        for role, token in self.tokens.items():
            stand.file(
                f"token-{token['id']}.json",
                json.dumps({"success": True, "result": token}),
            )
        stand.add(
            "curl",
            "cat >/dev/null\n"
            + ("echo '{\"success\": false}'; exit 0\n" if refuse else "")
            + 'url="${@: -1}"\n'
            'case "$url" in\n'
            f'  */accounts/{self.account}/tokens\\?*) cat "$FAKE_DIR/list.json";;\n'
            f'  */accounts/{self.account}/tokens/*) cat "$FAKE_DIR/token-${{url##*/}}.json";;\n'
            "  *) echo '{\"success\": false}';;\n"
            "esac",
        )
        stand.add(
            "sops",
            'case "$1" in\n'
            f'  decrypt) echo \'{{"CLOUDFLARE_API_TOKEN":"{self.credential}"}}\';;\n'
            '  set) cat > "$FAKE_DIR/set.$(echo "${@: -1}" | tr -dc a-z_)";;\n'
            "esac",
        )

    def written(self, key):
        path = self.tree.stand.dir / f"set.{key}"
        return json.loads(path.read_text()) if path.exists() else None

    def run(self):
        return self.tree.run("tokens/generate-inputs")


@pytest.fixture
def world(tmp_path):
    w = World(Tree(tmp_path))
    w.install()
    return w


def test_the_inputs_are_what_the_platform_holds(world):
    zone_policy = {
        "effect": "allow",
        "resources": world.zone,
        "permission_groups": [group("Zone Read")],
    }
    world.tokens["plan"]["policies"].append(zone_policy)
    world.install()
    result = world.run()
    assert result.returncode == 0, result.stderr
    assert world.written("cloudflare_account_id") == world.account
    assert world.written("pipeline_token_ids") == {
        role: token["id"] for role, token in world.tokens.items()
    }
    other = world.written("pipeline_token_other_policies")
    assert other["apply"] == []
    assert [p["permission_groups"] for p in other["plan"]] == [
        [{"id": zone_policy["permission_groups"][0]["id"]}]
    ]
    assert json.loads(other["plan"][0]["resources"]) == world.zone
    held = world.written("pipeline_token_held")
    assert len(held["plan"]) == len(world.groups["plan"]) + 1
    assert len(held["apply"]) == len(world.groups["apply"])
    assert all("#" in entry for entry in held["plan"] + held["apply"])


def test_a_permission_beside_the_declared_ones_in_the_account_policy_is_kept(world):
    extra = group("Pages Read")
    world.tokens["apply"]["policies"][0]["permission_groups"].append(extra)
    world.install()
    result = world.run()
    assert result.returncode == 0, result.stderr
    other = world.written("pipeline_token_other_policies")
    assert other["apply"][0]["permission_groups"] == [{"id": extra["id"]}]
    assert json.loads(other["apply"][0]["resources"]) == world.whole
    assert "Pages Read" in result.stdout, "the name is printed, and only the name"


def test_a_declared_permission_the_token_lacks_is_announced_and_not_held(world):
    lacking = world.groups["plan"].pop()
    world.tokens["plan"]["policies"][0]["permission_groups"].remove(lacking)
    world.install()
    result = world.run()
    assert result.returncode == 0, result.stderr
    assert f"plan: to add on the next apply: {lacking['name']}" in result.stdout
    held = world.written("pipeline_token_held")["plan"]
    assert not any(entry.endswith("#" + lacking["id"]) for entry in held)


def test_nothing_secret_or_identifying_is_printed(world):
    world.tokens["plan"]["policies"].append(
        {
            "effect": "allow",
            "resources": world.zone,
            "permission_groups": [group("Zone Read")],
        }
    )
    world.install()
    result = world.run()
    printed = result.stdout + result.stderr
    secrets_to_hide = [world.credential, world.account]
    secrets_to_hide += [t["id"] for t in world.tokens.values()]
    secrets_to_hide += [k.rsplit(".", 1)[1] for k in world.zone]
    assert not leaks(printed, secrets_to_hide)
    curl = "".join(world.tree.stand.calls("curl"))
    sops = "".join(world.tree.stand.calls("sops"))
    assert world.credential not in curl, (
        "the credential is not an argument of a command"
    )
    for value in secrets_to_hide:
        assert value not in sops, (
            "no value is an argument of sops: it is read on standard input"
        )


def test_the_credential_is_the_one_that_reads_and_no_call_writes(world):
    world.run()
    assert not writes(world.tree.stand.calls("curl"))
    decrypts = [c for c in world.tree.stand.calls("sops") if c.startswith("decrypt")]
    assert len(decrypts) == 1 and decrypts[0].endswith("secrets/plan.enc.yaml")


@pytest.mark.parametrize(
    "case",
    ["refused", "token_missing", "token_twice", "more_than_a_page"],
)
def test_a_platform_that_does_not_answer_as_expected_writes_nothing(world, case):
    if case == "refused":
        world.install(refuse=True)
    elif case == "token_missing":
        world.tokens["apply"]["name"] = "another"
        world.install()
    elif case == "token_twice":
        world.install(extra_tokens=[{"id": hex32(), "name": PLAN_NAME}])
    else:
        world.install(extra_tokens=[])
        listing = json.loads((world.tree.stand.dir / "list.json").read_text())
        listing["result_info"]["total_count"] = 1000
        world.tree.stand.file("list.json", json.dumps(listing))
    result = world.run()
    assert result.returncode == 1
    assert world.tree.stand.calls("sops") == [
        "decrypt --output-type json " + str(world.tree.root / "secrets/plan.enc.yaml")
    ]


def test_a_platform_that_does_not_answer_as_expected_writes_nothing_detects_violation(
    world,
):
    assert world.run().returncode == 0
    assert world.written("pipeline_token_ids")


def leaks(text, values):
    return [v for v in values if v in text]


def writes(calls):
    return [c for c in calls if "-X" in c or "--data" in c]


def test_the_inputs_are_what_the_platform_holds_detects_violation(world):
    world.install(refuse=True)
    world.run()
    assert world.written("pipeline_token_ids") is None


def test_a_permission_beside_the_declared_ones_in_the_account_policy_is_kept_detects_violation(
    world,
):
    world.run()
    assert world.written("pipeline_token_other_policies") == {"plan": [], "apply": []}


def test_a_declared_permission_the_token_lacks_is_announced_and_not_held_detects_violation(
    world,
):
    result = world.run()
    assert "plan: to add on the next apply: none" in result.stdout


def test_nothing_secret_or_identifying_is_printed_detects_violation(world):
    assert leaks(f"printed {world.credential}", [world.credential])
    assert not leaks("printed", [world.credential])


def test_the_credential_is_the_one_that_reads_and_no_call_writes_detects_violation():
    assert writes(["-X PUT https://example.invalid"])
    assert not writes(["--silent --config - https://example.invalid"])
