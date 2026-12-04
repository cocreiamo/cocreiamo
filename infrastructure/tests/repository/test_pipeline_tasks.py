"""The tasks of the pipeline and of the maintainer, run as processes against stand-ins.

Each task runs from a copy of `mise-tasks/` in a temporary tree, with `MISE_PROJECT_ROOT` at a
temporary root that holds the units, the secrets files and the apps of the case. Every tool
that reaches a platform (`gh`, `curl`, `sops`, `gcloud`, `terragrunt`, `tofu`, `openssl`,
`cf-terraforming`) is a stand-in on the path that records its call, so a refusal that regresses
shows as "the tool was called" and nothing real ever starts. No network.
"""

import json
import os
import shutil
import stat
from pathlib import Path

import pytest
from standins import StandIns

ROOT = Path(__file__).resolve().parents[2]
MARKER = "marker-91c2e4-never-public"
OPAQUE = "opaque-value-31b7"


class Tree:
    """A temporary copy of the tasks, a temporary root, and the stand-ins."""

    def __init__(self, tmp_path):
        self.stand = StandIns(tmp_path / "stand")
        self.tasks = tmp_path / "mise-tasks"
        shutil.copytree(ROOT / "mise-tasks", self.tasks)
        self.root = tmp_path / "root"
        self.root.mkdir()
        for tool in ("gcloud", "sops", "tofu"):
            self.stand.add(tool)
        self.stand.add("gcloud", "echo access-token-from-gcloud")
        # `sops decrypt` gives an empty object of credentials; `encrypt` passes its input on.
        self.stand.add("sops", 'case "$1" in decrypt) echo "{}";; *) cat >/dev/null; echo "{}";; esac')

    def replace(self, task, body="exit 0"):
        """A stand-in for a sibling task that the task under test calls."""
        path = self.tasks / "pipeline" / task
        path.write_text(f"#!/bin/bash\nprintf '%s\\n' \"$*\" >> \"$FAKE_DIR/{task}.calls\"\n{body}\n")
        path.chmod(path.stat().st_mode | stat.S_IXUSR)

    def write(self, name, text=""):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def run(self, task, *arguments, stdin=None, **env):
        return self.stand.run(
            [self.tasks / task, *arguments],
            input=stdin,
            cwd=self.root,
            MISE_PROJECT_ROOT=str(self.root),
            GOOGLE_OAUTH_ACCESS_TOKEN="already-signed-in",
            **env,
        )


@pytest.fixture
def tree(tmp_path):
    return Tree(tmp_path)


# ---- pipeline:apply -----------------------------------------------------------------------------


def apply_tree(tree, units, with_plan=True, with_hcl=True):
    tree.stand.add("terragrunt")
    tree.replace("merge-settings")
    artifact = tree.root / ".cache" / "pipeline" / "artifact"
    artifact.mkdir(parents=True)
    (artifact / "units").write_text("".join(f"{u}\n" for u in units))
    for unit in units:
        if with_hcl:
            tree.write(f"{unit}/terragrunt.hcl", "")
        if with_plan:
            plan = artifact / "plans" / unit / "tfplan.tfplan"
            plan.parent.mkdir(parents=True)
            plan.write_text("plan")
    return artifact


def test_apply_applies_only_the_saved_plans_of_the_listed_units_and_removes_them(tree):
    artifact = apply_tree(tree, ["dns", "tenants/a-b"])
    result = tree.run("pipeline/apply")
    assert result.returncode == 0, result.stderr
    (call,) = tree.stand.calls("terragrunt")
    assert "--filter ./dns --filter ./tenants/a-b" in call
    assert "-- apply -input=false" in call and "plan" not in call.split("--")[-1]
    assert tree.stand.calls("tofu") == [], "it never plans again"
    assert (tree.stand.dir / "merge-settings.calls").read_text().strip() == "--apply"
    assert not (artifact / "plans").exists(), "the plans are removed after the apply"


@pytest.mark.parametrize("unit", ["../x", "/abs", "UPPER", "a b", "-x", "a;b", "a/../b"])
def test_apply_refuses_a_name_that_is_not_a_unit_before_any_terragrunt_call(tree, unit):
    apply_tree(tree, [], with_plan=False)
    (tree.root / ".cache/pipeline/artifact/units").write_text(f"{unit}\n")
    result = tree.run("pipeline/apply")
    assert result.returncode == 1
    assert "not a unit: refused" in result.stderr
    assert tree.stand.calls("terragrunt") == []


def test_apply_refuses_a_directory_without_a_terragrunt_file(tree):
    apply_tree(tree, ["dns"], with_hcl=False)
    result = tree.run("pipeline/apply")
    assert result.returncode == 1 and "not a unit: refused" in result.stderr
    assert tree.stand.calls("terragrunt") == []


def test_apply_refuses_a_unit_without_a_saved_plan(tree):
    apply_tree(tree, ["dns"], with_plan=False)
    result = tree.run("pipeline/apply")
    assert result.returncode == 1 and "dns: no saved plan" in result.stderr
    assert tree.stand.calls("terragrunt") == []


def test_apply_with_no_unit_applies_nothing(tree):
    apply_tree(tree, [])
    result = tree.run("pipeline/apply")
    assert result.returncode == 0 and "nothing to apply" in result.stdout
    assert tree.stand.calls("terragrunt") == []


def test_apply_reports_the_failure_of_the_run_and_still_removes_the_artifact(tree):
    artifact = apply_tree(tree, ["dns"])
    tree.stand.add("terragrunt", "exit 3")
    result = tree.run("pipeline/apply")
    assert result.returncode == 3
    assert not (artifact / "plans").exists()


# ---- pipeline:handover --------------------------------------------------------------------------


@pytest.fixture
def handover(tree):
    tree.stand.add("gh", 'cat > "$FAKE_DIR/gh.stdin"')
    tree.stand.add("curl", 'echo \'{"token":"installation-token"}\'')
    tree.stand.add("openssl", "cat >/dev/null; echo signed")
    tree.write("secrets/apply/MY_KEY.enc.yaml")
    return tree


def hand(tree, line, **env):
    tree.write("secrets/handovers", line + "\n")
    return tree.run(
        "pipeline/handover",
        GITHUB_APP_ID="1",
        GITHUB_APP_PEM_FILE="pem",
        GITHUB_APP_INSTALLATION_ID="2",
        **{"MY_KEY": OPAQUE, **env},
    )


def test_a_handover_gives_the_value_to_the_environment_through_stdin_only(handover):
    result = hand(handover, "MY_KEY anima promote")
    assert result.returncode == 0, result.stderr
    assert "MY_KEY: handed to promote of anima" in result.stdout
    assert handover.stand.calls("gh") == ["secret set MY_KEY --repo cocreiamo/anima --env promote"]
    assert (handover.stand.dir / "gh.stdin").read_text() == OPAQUE
    everything = result.stdout + result.stderr + "".join(
        "".join(handover.stand.calls(t)) for t in ("gh", "curl", "openssl", "sops")
    )
    assert OPAQUE not in everything, "the value is on no command line and in no output"


def test_a_handover_can_take_another_name_and_the_repository_itself(handover):
    result = hand(handover, "MY_KEY anima - OTHER_NAME")
    assert result.returncode == 0, result.stderr
    assert handover.stand.calls("gh") == ["secret set OTHER_NAME --repo cocreiamo/anima"]


@pytest.mark.parametrize(
    "line",
    [
        "MY_KEY anima promote OTHER extra",  # a fifth field
        "my_key anima promote",  # name not in capitals
        "MY_KEY anima promote lower",  # `as` not in capitals
        "MY_KEY Anima promote",  # repository in capitals
        "MY_KEY anima/x promote",  # a path, not a repository
        "MY_KEY anima Promote",  # Environment in capitals
        "MY_KEY anima",  # no Environment
    ],
)
def test_a_line_that_is_not_a_handover_is_refused_before_anything_is_written(handover, line):
    result = hand(handover, line)
    assert result.returncode == 1
    assert "not a handover: refused" in result.stderr
    assert handover.stand.calls("gh") == []


def test_a_credential_without_a_file_in_secrets_apply_is_refused(handover):
    result = hand(handover, "OTHER_KEY anima promote", OTHER_KEY="v")
    assert result.returncode == 1 and "not a credential of secrets/apply/" in result.stderr
    assert handover.stand.calls("gh") == []


def test_a_credential_that_was_not_decrypted_is_refused(handover):
    result = hand(handover, "MY_KEY anima promote", MY_KEY="")
    assert result.returncode == 1 and "not a credential of secrets/apply/" in result.stderr
    assert handover.stand.calls("gh") == []


def test_a_list_with_nothing_in_it_hands_nothing_over(handover):
    handover.write("secrets/handovers", "# only a comment\n\n")
    result = handover.run("pipeline/handover")
    assert result.returncode == 0 and "nothing to hand over" in result.stdout
    assert handover.stand.calls("gh") == [] and handover.stand.calls("sops") == []


def test_a_failed_handover_names_the_credential_and_not_its_value(handover):
    handover.stand.add("gh", "exit 1")
    result = hand(handover, "MY_KEY anima promote")
    assert result.returncode == 1
    assert "MY_KEY: could not be handed to promote of anima" in result.stderr
    assert OPAQUE not in result.stdout + result.stderr


def test_the_signed_claim_is_short_lived(handover):
    result = hand(handover, "MY_KEY anima promote")
    assert result.returncode == 0, result.stderr
    (call,) = handover.stand.calls("curl")
    assert "api.github.com/app/installations/2/access_tokens" in call
    assert "Authorization: Bearer" in call


# ---- pipeline:heartbeat ---------------------------------------------------------------------------


def beat(tree, url):
    tree.stand.add("terragrunt", f"printf '%s' '{url}'" if url is not None else "exit 1")
    tree.stand.add("curl")
    tree.write("monitoring/terragrunt.hcl")
    return tree.run("pipeline/heartbeat")


def test_the_heartbeat_calls_an_address_of_the_service_once_and_never_prints_it(tree):
    url = "https://hc-ping.com/0a1b2c3d-4e5f"
    result = beat(tree, url)
    assert result.returncode == 0, result.stderr
    (call,) = tree.stand.calls("curl")
    assert call.endswith(url) and "--fail" in call and "--retry 3" in call
    assert url not in result.stdout + result.stderr


@pytest.mark.parametrize(
    "url",
    [
        "http://hc-ping.com/0a1b",
        "https://example.org/0a1b",
        "https://hc-ping.com/XYZ",
        "https://hc-ping.com/0a1b?x=1",
        "https://hc-ping.com.evil.test/0a1b",
        "",
        None,
    ],
)
def test_an_address_that_is_not_the_heartbeat_is_never_called(tree, url):
    result = beat(tree, url)
    assert result.returncode == 1
    assert "the heartbeat has no address yet" in result.stderr
    assert tree.stand.calls("curl") == []


# ---- pipeline:plan --------------------------------------------------------------------------------


PLAN = {
    "resource_changes": [
        {
            "address": "terraform_data.created",
            "change": {"actions": ["create"], "after": {"secret": MARKER}},
        }
    ]
}
NO_CHANGE = {
    "resource_changes": [
        {"address": "terraform_data.same", "change": {"actions": ["no-op"], "after": {"v": MARKER}}}
    ]
}


def plan_tree(tree, plans):
    """A terragrunt that writes the plans {unit: plan} into the directory it is given."""
    for name in ("apps", "merge-settings", "classify"):
        tree.replace(name)
    for unit, plan in plans.items():
        (tree.stand.dir / f"{unit}.json").write_text(json.dumps(plan))
    tree.stand.add(
        "terragrunt",
        """for ((i=1; i<=$#; i++)); do
  [ "${!i}" = --json-out-dir ] && j=$((i+1)) && dir="${!j}"
done
for f in "$FAKE_DIR"/*.json; do
  unit="$(basename "$f" .json)"
  mkdir -p "$dir/$unit"; cp "$f" "$dir/$unit/tfplan.json"
done
echo "$MARKER_OUTPUT"
""",
    )
    tree.write("dns/terragrunt.hcl")


def test_the_plan_lists_only_the_units_that_change_and_prints_no_value(tree):
    plan_tree(tree, {"dns": PLAN, "edge": NO_CHANGE})
    output = tree.root / "github-output"
    result = tree.run("pipeline/plan", GITHUB_OUTPUT=str(output), MARKER_OUTPUT=MARKER)
    assert result.returncode == 0, result.stderr
    pipeline = tree.root / ".cache" / "pipeline"
    assert (pipeline / "artifact" / "units").read_text() == "dns\n"
    summary = (pipeline / "summary.md").read_text()
    assert "- `terraform_data.created`: create" in summary
    assert "**edge**: no change" in summary
    assert output.read_text() == "changes=true\n"
    shown = result.stdout + result.stderr + summary
    assert MARKER not in shown, "neither the plan nor what the tool printed is public"
    assert not (pipeline / "json").exists(), "the unencrypted plans are removed"
    assert not (pipeline / "log" / "plan.log").exists(), "the log is sealed, not kept in clear"


def test_the_plan_of_a_change_free_run_reports_no_changes(tree):
    plan_tree(tree, {"edge": NO_CHANGE})
    output = tree.root / "github-output"
    result = tree.run("pipeline/plan", GITHUB_OUTPUT=str(output), MARKER_OUTPUT="")
    assert result.returncode == 0
    assert output.read_text() == "changes=false\n"
    assert (tree.root / ".cache/pipeline/artifact/units").read_text() == ""


def test_the_plan_excludes_the_cache_and_does_not_lock_the_state(tree):
    plan_tree(tree, {"dns": PLAN})
    tree.run("pipeline/plan", MARKER_OUTPUT="")
    (call,) = tree.stand.calls("terragrunt")
    assert "--filter !./.cache/**" in call
    assert "-- plan -input=false -lock=false" in call
    assert "origin/main" not in call


def test_the_affected_plan_compares_with_the_main_branch(tree):
    plan_tree(tree, {"dns": PLAN})
    tree.run("pipeline/plan", "--affected", usage_affected="true", MARKER_OUTPUT="")
    (call,) = tree.stand.calls("terragrunt")
    assert "--filter [origin/main...HEAD]" in call


def test_a_plan_whose_apps_differ_fails_the_run(tree):
    plan_tree(tree, {"dns": PLAN})
    tree.replace("apps", "echo difference; exit 1")
    result = tree.run("pipeline/plan", MARKER_OUTPUT="")
    assert result.returncode == 1
    assert "difference" in (tree.root / ".cache/pipeline/summary.md").read_text()


def test_a_merge_setting_difference_is_a_change_not_a_failure(tree):
    plan_tree(tree, {"edge": NO_CHANGE})
    tree.replace("merge-settings", "echo difference; exit 1")
    output = tree.root / "github-output"
    result = tree.run("pipeline/plan", GITHUB_OUTPUT=str(output), MARKER_OUTPUT="")
    assert result.returncode == 0
    assert output.read_text() == "changes=true\n"


# ---- pipeline:apps ---------------------------------------------------------------------------------


APP = {
    "name": "demo",
    "description": "A demo",
    "default_permissions": {"contents": "read", "issues": "write"},
    "default_events": ["push", "issues"],
}
INSTALLATION = {
    "app_slug": "demo",
    "permissions": {"issues": "write", "contents": "read"},
    "events": ["issues", "push"],
}


PLATFORM_APP = {
    "name": "demo",
    "description": "A demo",
    "permissions": {"contents": "read", "issues": "write"},
    "events": ["push", "issues"],
}


def apps_run(tree, app=None, installations=None):
    """The file holds `default_*`; the platform answers with `permissions` and `events`."""
    tree.write("apps/demo.json", json.dumps(APP))
    tree.stand.file("app.json", json.dumps({**PLATFORM_APP, **(app or {})}))
    items = [INSTALLATION] if installations is None else installations
    tree.stand.file("installations.json", "\n".join(json.dumps(i) for i in items))
    tree.stand.add(
        "gh",
        """case "$*" in
  *installations*) cat "$FAKE_DIR/installations.json";;
  *apps/*) cat "$FAKE_DIR/app.json";;
esac""",
    )
    return tree.run("pipeline/apps")


def test_apps_that_match_their_files_pass(tree):
    result = apps_run(tree)
    assert result.returncode == 0, result.stdout
    assert "Every App and installation matches" in result.stdout


@pytest.mark.parametrize(
    "case, expected",
    [
        ({"installations": []}, "no installation in the organization"),
        (
            {"installations": [{**INSTALLATION, "permissions": {"contents": "write"}}]},
            "the installation was granted other permissions",
        ),
        (
            {"installations": [{**INSTALLATION, "events": ["push"]}]},
            "the installation receives other events",
        ),
        ({"app": {"name": "other"}}, "the App has another name"),
        ({"app": {"description": "other"}}, "the App has another description"),
        ({"app": {"permissions": {}}}, "the App asks for other permissions"),
        ({"app": {"events": ["push"]}}, "the App subscribes to other events"),
        (
            {"installations": [INSTALLATION, {**INSTALLATION, "app_slug": "stranger"}]},
            "apps/stranger.json: installed in the organization, but no file describes it",
        ),
    ],
)
def test_each_difference_of_an_app_is_one_line_and_a_failure(tree, case, expected):
    result = apps_run(tree, app=case.get("app"), installations=case.get("installations"))
    assert result.returncode == 1
    assert expected in result.stdout
    assert "Every App and installation matches" not in result.stdout


# ---- secrets:set -----------------------------------------------------------------------------------


@pytest.fixture
def secrets(tree):
    tree.write("secrets/plan.enc.yaml", "original")
    (tree.root / "secrets" / "apply").mkdir()
    # `sops encrypt` writes the "encrypted" file; the argument list is what the test reads.
    tree.stand.add(
        "sops",
        'case "$1" in decrypt) echo "{\\"A\\":\\"1\\"}";; *) cat; esac',
    )
    return tree


def set_secret(tree, name, value, *flags):
    return tree.run("secrets/set", *flags, stdin=value, usage_name=name,
                    **({"usage_apply": "true"} if flags else {}))


def test_a_secret_is_written_into_its_file_without_the_value_on_any_command_line(secrets):
    result = set_secret(secrets, "NEW_TOKEN", OPAQUE)
    assert result.returncode == 0, result.stderr
    written = (secrets.root / "secrets" / "plan.enc.yaml").read_text()
    assert OPAQUE in written and '"A"' in written, "the value joins the existing ones"
    assert not (secrets.root / "secrets" / "plan.enc.yaml.new").exists()
    calls = "".join("".join(secrets.stand.calls(t)) for t in ("sops", "gcloud"))
    assert OPAQUE not in calls
    assert OPAQUE not in result.stdout + result.stderr


def test_an_apply_credential_is_its_own_file_and_the_plan_credentials_are_untouched(secrets):
    result = set_secret(secrets, "NEW_TOKEN", OPAQUE, "--apply")
    assert result.returncode == 0, result.stderr
    assert OPAQUE in (secrets.root / "secrets" / "apply" / "NEW_TOKEN.enc.yaml").read_text()
    assert (secrets.root / "secrets" / "plan.enc.yaml").read_text() == "original"


@pytest.mark.parametrize("name", ["lower", "1ABC", "A-B", "A B", "A;B"])
def test_a_name_that_is_not_a_variable_is_refused_before_any_sign_in(secrets, name):
    result = set_secret(secrets, name, OPAQUE)
    assert result.returncode == 2
    assert secrets.stand.calls("gcloud") == [] and secrets.stand.calls("sops") == []


@pytest.mark.parametrize("value", ["", "\n"])
def test_an_empty_value_writes_nothing(secrets, value):
    result = set_secret(secrets, "NEW_TOKEN", value)
    assert result.returncode == 1 and "nothing is written" in result.stderr
    assert (secrets.root / "secrets" / "plan.enc.yaml").read_text() == "original"
    assert not list((secrets.root / "secrets").glob("*.new"))


def test_a_failed_encryption_leaves_the_old_file_whole(secrets):
    secrets.stand.add("sops", 'case "$1" in decrypt) echo "{}";; *) cat >/dev/null; exit 1;; esac')
    result = set_secret(secrets, "NEW_TOKEN", OPAQUE)
    assert result.returncode != 0
    assert (secrets.root / "secrets" / "plan.enc.yaml").read_text() == "original"


# ---- bootstrap --------------------------------------------------------------------------------------


@pytest.fixture
def bootstrap(tree):
    tree.stand.add("terragrunt")
    tree.stand.add("gh", "echo gh-token")
    tree.write("bootstrap/terragrunt.hcl")
    return tree


def test_bootstrap_without_an_argument_is_a_usage_error_and_runs_nothing(bootstrap):
    result = bootstrap.run("bootstrap")
    assert result.returncode == 2 and "usage:" in result.stderr
    assert bootstrap.stand.calls("terragrunt") == []


def test_bootstrap_plan_writes_a_plan_file_and_apply_uses_it(bootstrap):
    plan = f"{bootstrap.root}/.cache/plans/bootstrap.tfplan"
    assert bootstrap.run("bootstrap", "plan").returncode == 0
    assert bootstrap.run("bootstrap", "apply").returncode == 0
    planned, applied = bootstrap.stand.calls("terragrunt")
    assert planned == f"run -- plan -input=false -out={plan}"
    assert applied == f"run -- apply -input=false {plan}"


def test_the_local_state_is_a_feature_flag_only_when_asked_for(bootstrap):
    bootstrap.run("bootstrap", "plan")
    bootstrap.run("bootstrap", "plan", BOOTSTRAP_LOCAL_STATE="1")
    bootstrap.run("bootstrap", "plan", BOOTSTRAP_LOCAL_STATE="0")
    plain, local, other = bootstrap.stand.calls("terragrunt")
    assert "--feature" not in plain and "--feature local_state=true" in local
    assert "--feature" not in other


def test_bootstrap_passes_another_argument_through_and_prints_no_token(bootstrap):
    result = bootstrap.run("bootstrap", "state", "list")
    assert result.returncode == 0
    assert bootstrap.stand.calls("terragrunt") == ["run -- state list"]
    assert "gh-token" not in result.stdout + result.stderr


# ---- adopt:draft -------------------------------------------------------------------------------------


@pytest.mark.parametrize("kind", ["google_project", "cloudflare", "cloudflare_", "cloudflare_X", "cloudflare_a;b"])
def test_a_kind_that_is_not_a_cloudflare_resource_is_refused_and_writes_nothing(tree, kind):
    result = tree.run("adopt/draft", usage_kind=kind)
    assert result.returncode == 2
    assert tree.stand.calls("tofu") == [] and tree.stand.calls("sops") == []
    assert not (tree.root / ".cache" / "draft").exists()


def test_a_draft_stays_in_the_cache(tree):
    tree.stand.add("cf-terraforming", "echo 'resource \"cloudflare_zone\" \"a\" {}'")
    result = tree.run("adopt/draft", usage_kind="cloudflare_zone", usage_zone="z1")
    assert result.returncode == 0, result.stderr
    assert "1 resources" in result.stdout
    written = {p.relative_to(tree.root).parts[0] for p in tree.root.rglob("*") if p.is_file()}
    assert written == {".cache"}
    assert (tree.root / ".cache" / "draft" / "cloudflare_zone.z1.tf").is_file()
    assert "--zone z1" in tree.stand.calls("cf-terraforming")[0]


# ---- plan:show ---------------------------------------------------------------------------------------


@pytest.mark.parametrize("run", ["abc", "12a", "../x", "1 2", ""])
def test_a_run_id_that_is_not_a_number_is_refused_before_anything_is_downloaded(tree, run):
    tree.stand.add("gh")
    result = tree.run("plan/show", usage_run=run) if run else tree.run("plan/show")
    assert result.returncode != 0
    assert tree.stand.calls("gh") == []


def test_a_run_is_downloaded_into_the_cache_only(tree):
    tree.stand.add("gh", 'mkdir -p "$5"')
    result = tree.run("plan/show", usage_run="42")
    assert result.returncode == 0, result.stderr
    assert tree.stand.calls("gh") == [f"run download 42 --dir {tree.root}/.cache/shown/42"]


# ---- pipeline/lib.sh: what a run prints and keeps ----------------------------------------------------


def lib(tree, script):
    return tree.stand.run(
        ["bash", "-c", f'set -euo pipefail; source "{tree.tasks}/pipeline/lib.sh"; {script}'],
        cwd=tree.root,
        MISE_PROJECT_ROOT=str(tree.root),
    )


def test_the_result_of_a_run_is_the_name_and_outcome_of_each_unit_and_nothing_else(tree):
    report = [
        {"Name": "dns", "Result": "succeeded", "Detail": MARKER},
        {"Name": "edge", "Result": "failed", "Reason": "run failed", "Output": MARKER},
    ]
    tree.write(".cache/pipeline/report.json", json.dumps(report))
    result = lib(tree, "results")
    assert result.stdout.splitlines() == ["dns: succeeded", "edge: failed (run failed)"]
    assert MARKER not in result.stdout + result.stderr


def test_a_run_without_a_report_says_that_no_unit_was_run(tree):
    assert lib(tree, "results").stdout.strip() == "no unit was run"


def test_a_log_is_encrypted_and_the_clear_copy_is_removed(tree):
    tree.write(".cache/pipeline/log/plan.log", MARKER)
    tree.stand.add("sops", "echo '{\"sealed\":true}'")
    result = lib(tree, "seal plan")
    assert result.returncode == 0, result.stderr
    assert (tree.root / ".cache/pipeline/artifact/plan.log.enc.json").read_text().strip() == '{"sealed":true}'
    assert not (tree.root / ".cache/pipeline/log/plan.log").exists()


def test_a_log_that_cannot_be_encrypted_is_kept_nowhere(tree):
    tree.write(".cache/pipeline/log/plan.log", MARKER)
    tree.stand.add("sops", "exit 1")
    result = lib(tree, "seal plan")
    assert "not kept" in result.stderr
    assert not (tree.root / ".cache/pipeline/log/plan.log").exists()
    assert not (tree.root / ".cache/pipeline/artifact/plan.log.enc.json").exists()
    assert MARKER not in result.stdout + result.stderr


def test_credentials_reach_the_environment_of_the_command_and_are_not_printed(tree):
    tree.stand.add("sops", 'echo \'{"PLAIN_TOKEN":"' + OPAQUE + '"}\'')
    result = lib(tree, 'credentials plan; test "$PLAIN_TOKEN" = "' + OPAQUE + '"')
    assert result.returncode == 0, result.stderr
    assert OPAQUE not in result.stdout + result.stderr


# ---- code:test -----------------------------------------------------------------------------------------


def test_code_test_tests_every_directory_that_holds_a_tftest_file_and_fails_when_one_fails(tree):
    tree.stand.add("tofu", '[ "$1 $2" != "-chdir=./bad test" ] || { echo failing; exit 1; }')
    for unit in ("good", "bad", "nested/inner"):
        tree.write(f"{unit}/tests/x.tftest.hcl")
    tree.write("untested/main.tf")
    tree.write(".cache/tofu/old/tests/y.tftest.hcl")
    result = tree.run("code/test")
    assert result.returncode != 0
    tested = sorted(
        c.split()[0].removeprefix("-chdir=")
        for c in tree.stand.calls("tofu")
        if c.endswith(" test")
    )
    assert tested == ["./bad", "./good", "./nested/inner"]
    assert "failing" in result.stdout


def test_code_test_passes_when_every_unit_passes(tree):
    tree.write("good/tests/x.tftest.hcl")
    assert tree.run("code/test").returncode == 0
