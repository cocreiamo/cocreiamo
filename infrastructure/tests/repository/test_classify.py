"""The approval of an apply by the pipeline (ADR-0021): the classification of the plans, the
list of doors, the verdict of the reviewer and the choice of the Environment.

They run the decisions on plans written here as data; what only a run on GitHub shows (the
Environment, the reviewer's status) is not verified here.
"""

import copy
import json
import importlib.util
import re
import sys

from sysml_model import ROOT

TASK = ROOT / "mise-tasks" / "pipeline" / "classify_tool.py"
spec = importlib.util.spec_from_file_location("classify_tool", TASK)
tool = importlib.util.module_from_spec(spec)
sys.modules["classify_tool"] = tool
spec.loader.exec_module(tool)

DOORS = tool.load_doors()


def plan(*changes):
    return {
        "format_version": "1.2",
        "resource_changes": [
            {
                "address": address,
                "type": kind,
                "change": {"actions": actions, **extra},
            }
            for address, kind, actions, extra in changes
        ],
    }


RECORD = ("cloudflare_dns_record.www", "cloudflare_dns_record")


def one(actions, extra=None, address=RECORD[0], kind=RECORD[1]):
    return plan((address, kind, actions, extra or {}))


def reasons(plans, units=None, changed=(), **flags):
    clear, found = tool.classify(
        plans,
        units if units is not None else list(plans),
        DOORS,
        list(changed),
        **flags,
    )
    assert clear == (not found)
    return sorted({reason for _, _, reason in found})


def test_a_create_or_an_update_of_a_reversible_type_is_clear():
    assert reasons({"dns": one(["create"])}) == []
    assert reasons({"dns": one(["update"])}) == []
    assert reasons({"dns": one(["no-op"])}) == []
    assert reasons({"dns": {"format_version": "1.2"}}) == []


def test_a_create_or_an_update_of_a_reversible_type_is_clear_detects_violation():
    assert reasons({"dns": one(["delete"])}) == ["destroy"]
    assert reasons({"dns": one(["delete", "create"])}) == ["replace"]
    assert reasons({"dns": one(["create", "delete"])}) == ["replace"]
    assert reasons({"dns": one(["no-op"], {"importing": {"id": "x"}})}) == ["import"]
    assert reasons({"dns": one(["create"], {"importing": {"id": "x"}})}) == ["import"]


def test_a_door_is_not_clear_whatever_its_action():
    secret = one(
        ["update"], address="github_actions_secret.x", kind="github_actions_secret"
    )
    assert reasons({"u": secret}) == ["door (github_actions_secret)"]
    ruleset = plan(("a.b", "github_repository_ruleset", ["create"], {}))
    assert reasons({"u": ruleset}) == ["door (github_repository_ruleset)"]


def test_a_door_is_not_clear_whatever_its_action_detects_violation():
    # The same action on a reversible type is clear: the list is what decides.
    assert reasons({"u": one(["update"])}) == []
    assert (
        reasons({"u": plan(("a.b", "github_repository_ruleset", ["no-op"], {}))}) == []
    )


def test_what_is_not_recognised_is_a_door():
    unknown = one(["create"], kind="some_new_resource")
    assert reasons({"u": unknown}) == ["unknown type (some_new_resource)"]
    assert reasons({"u": one(["forget"])}) == ["forget"]
    moved = one(["create"])
    moved["resource_changes"][0]["previous_address"] = "a.b"
    assert reasons({"u": moved}) == ["move"]


def test_what_is_not_recognised_is_a_door_detects_violation():
    assert reasons({"u": one(["create"], kind="cloudflare_dns_record")}) == []
    assert reasons({"u": one(["read"])}) == []


def test_what_cannot_be_read_is_a_door():
    assert reasons({"u": None}) == ["unreadable"]
    assert reasons({"u": {"resource_changes": []}}) == ["unreadable"]
    assert reasons({"u": {"format_version": "1.2", "errored": True}}) == ["unreadable"]
    assert reasons({"u": {"format_version": "1.2", "resource_changes": "x"}}) == [
        "unreadable"
    ]
    assert reasons({"u": plan(("a.b", "t", [], {}))}) == ["unreadable"]
    # A unit listed as changed whose plan is missing.
    assert reasons({}, units=["ghost"]) == ["unreadable"]
    # A changed resource that names no address.
    broken = {
        "format_version": "1.2",
        "resource_changes": [{"change": {"actions": ["create"]}}],
    }
    assert reasons({"u": broken}) == ["unreadable"]


def test_what_cannot_be_read_is_a_door_detects_violation():
    assert reasons({"u": {"format_version": "1.2", "resource_changes": []}}) == []
    assert reasons({"u": one(["update"])}, units=["u"]) == []


def test_a_door_unit_and_a_door_address_are_doors_of_their_own():
    doors = copy.deepcopy(DOORS)
    doors["door_addresses"] = ["cloudflare_dns_record.apex*"]
    clear, found = tool.classify(
        {"dns": one(["update"], address="cloudflare_dns_record.apex")},
        ["dns"],
        doors,
        [],
    )
    assert not clear and found[0][2] == "door (address)"
    clear, found = tool.classify(
        {"bootstrap": one(["create"])}, ["bootstrap"], DOORS, []
    )
    assert not clear and found[0][2] == "door (unit)"


def test_a_door_unit_and_a_door_address_are_doors_of_their_own_detects_violation():
    doors = copy.deepcopy(DOORS)
    doors["door_addresses"] = ["cloudflare_dns_record.apex*"]
    clear, _ = tool.classify(
        {"dns": one(["update"], address="cloudflare_dns_record.www")},
        ["dns"],
        doors,
        [],
    )
    assert clear
    clear, _ = tool.classify({"edge": one(["create"])}, ["edge"], DOORS, [])
    assert clear


def test_the_files_the_apply_runs_from_make_a_door_of_the_commit():
    for path in (
        ".github/workflows/apply.yml",
        "doors.toml",
        "mise-tasks/pipeline/classify_tool.py",
        "secrets/handovers",
        "apps/cocreiamo-ai-author.json",
        "bootstrap/identity.tf",
    ):
        assert reasons({"dns": one(["update"])}, changed=[path]) == ["control file"]
    # What the commit touches could not be read.
    clear, _ = tool.classify({"dns": one(["update"])}, ["dns"], DOORS, None)
    assert not clear


def test_the_files_the_apply_runs_from_make_a_door_of_the_commit_detects_violation():
    assert (
        reasons({"dns": one(["update"])}, changed=["dns/zones.tf", "work/x.md"]) == []
    )


def test_a_commit_of_the_monorepo_names_its_files_from_the_root():
    # Git names the files of a commit from the root of the repository: this folder's
    # control files carry its name, the workflows and the tool runner's are at the root.
    for path in (
        "infrastructure/doors.toml",
        "infrastructure/mise-tasks/pipeline/classify_tool.py",
        "infrastructure/secrets/handovers",
        "infrastructure/bootstrap/identity.tf",
        ".github/workflows/apply.yml",
        ".github/actions/install-tools/action.yml",
        "mise.toml",
        "mise.lock",
    ):
        assert reasons({"dns": one(["update"])}, changed=[path]) == ["control file"], (
            path
        )


def test_a_commit_of_the_monorepo_names_its_files_from_the_root_detects_violation():
    # What is not a control file of this folder, or of the root, is no door.
    for path in (
        "infrastructure/dns/zones.tf",
        "infrastructure/work/x.md",
        "services/status/mise.toml",
        "www/bootstrap/page.html",
        "architecture/doors.toml",
    ):
        assert reasons({"dns": one(["update"])}, changed=[path]) == [], path


def test_the_apps_that_differ_are_a_door():
    assert reasons({"u": one(["update"])}, apps_differ=True) == [
        "the Apps differ from their files"
    ]


def test_the_apps_that_differ_are_a_door_detects_violation():
    assert reasons({"u": one(["update"])}, apps_differ=False) == []


def test_the_plans_are_read_from_the_files_of_a_run(tmp_path):
    (tmp_path / "@HEAD" / "dns").mkdir(parents=True)
    (tmp_path / "@HEAD" / "dns" / "tfplan.json").write_text('{"format_version": "1.2"}')
    (tmp_path / "edge").mkdir()
    (tmp_path / "edge" / "tfplan.json").write_text("not json")
    assert tool.read_plans(tmp_path) == {"dns": {"format_version": "1.2"}, "edge": None}


def test_the_plans_are_read_from_the_files_of_a_run_detects_violation(tmp_path):
    assert tool.read_plans(tmp_path) == {}
    assert tool.read_units(tmp_path / "missing") is None


def test_the_output_names_addresses_and_reasons_and_nothing_else():
    secret_value = "marker-5b1e-never-public"
    leaking = one(
        ["update"], {"after": {"value": secret_value}}, kind="github_actions_secret"
    )
    clear, found = tool.classify({"u": leaking}, ["u"], DOORS, [])
    assert secret_value not in tool.render(clear, found)
    assert "may approve this apply itself" in tool.render(True, [])


def test_the_output_names_addresses_and_reasons_and_nothing_else_detects_violation():
    clear, found = tool.classify({"u": one(["delete"])}, ["u"], DOORS, [])
    assert "cloudflare_dns_record.www" in tool.render(clear, found)
    assert "may approve this apply itself" not in tool.render(clear, found)


# ---- The list of doors ----------------------------------------------------------------


def declared_types():
    found = set()
    for path in ROOT.rglob("*.tf"):
        parts = path.relative_to(ROOT).parts
        if parts[0] in (".cache", ".claude"):
            continue
        found |= set(
            re.findall(r'^resource "([a-z0-9_]+)"', path.read_text(), re.MULTILINE)
        )
    return found


def test_every_resource_type_of_the_code_is_classified_once():
    reversible, doors = set(DOORS["reversible"]), set(DOORS["doors"])
    assert not reversible & doors
    assert not declared_types() - reversible - doors
    assert all(DOORS["doors"].values()), "a door says what makes it irreversible"


def test_every_resource_type_of_the_code_is_classified_once_detects_violation():
    clear, _ = tool.classify(
        {"u": one(["create"], kind="a_type_nobody_listed")}, ["u"], DOORS, []
    )
    assert not clear
    assert "a_type_nobody_listed" not in declared_types()


def test_the_reviewer_named_in_the_list_is_an_app_of_this_repository():
    assert (ROOT / "apps" / f"{DOORS['verdict']['reviewer_app']}.json").is_file()


def test_the_reviewer_named_in_the_list_is_an_app_of_this_repository_detects_violation():
    assert not (ROOT / "apps" / "no-such-app.json").is_file()


# ---- The verdict ------------------------------------------------------------------------

SHA = "a" * 40
HEAD = "b" * 40


def pull(**over):
    return {
        "merged": True,
        "merge_commit_sha": SHA,
        "base": {"ref": "main"},
        "head": {"sha": HEAD},
        "user": {"login": "cocreiamo-ai-author[bot]"},
        **over,
    }


def status(
    state="success",
    writer="cocreiamo-ai-reviewer[bot]",
    head=HEAD,
    context="judge/verdict",
):
    return {
        "sha": head,
        "statuses": [
            {"context": context, "state": state, "creator": {"login": writer}}
        ],
    }


AUTHORS = ["cocreiamo-ai-author[bot]"]


def faults(**over):
    args = {"pull": pull(), "authors": AUTHORS, "status": status()} | over
    return tool.verdict_faults(
        SHA, args["pull"], args["authors"], args["status"], DOORS
    )


def test_a_positive_verdict_of_the_reviewer_on_the_head_holds():
    assert faults() == []


def test_a_positive_verdict_of_the_reviewer_on_the_head_holds_detects_violation():
    assert faults(pull=None)
    assert faults(pull=pull(merged=False))
    assert faults(pull=pull(merge_commit_sha="c" * 40))
    assert faults(pull=pull(base={"ref": "other"}))
    assert faults(status={"sha": HEAD, "statuses": []})
    assert faults(status=status(state="failure"))
    assert faults(status=status(state="pending"))
    assert faults(status=status(writer="somebody"))
    assert faults(status=status(context="other"))
    assert faults(status=status(head="c" * 40))
    # The reviewer is among the authors of the change.
    assert faults(authors=["cocreiamo-ai-reviewer[bot]"])
    assert faults(pull=pull(user={"login": "cocreiamo-ai-reviewer[bot]"}))


# ---- The decision -----------------------------------------------------------------------


def test_the_pipeline_approves_only_when_everything_holds():
    assert tool.decide(True, True, [])[0]


def test_the_pipeline_approves_only_when_everything_holds_detects_violation():
    assert not tool.decide(False, True, [])[0]
    assert not tool.decide(True, False, [])[0]
    assert not tool.decide(True, True, ["no verdict"])[0]
    assert not tool.decide(False, False, ["no verdict"])[0]


def gate_outputs(tmp_path, monkeypatch, steps):
    """The `auto` outputs of the gate, for each (doors text, read_pull) of `steps`."""
    out = tmp_path / "output"
    monkeypatch.setenv("GITHUB_OUTPUT", str(out))
    monkeypatch.setenv("PLAN_CLEAR", "true")
    for number, (doors, reader) in enumerate(steps):
        path = tmp_path / f"doors{number}.toml"
        if doors is not None:
            path.write_text(doors)
        monkeypatch.setattr(tool, "read_pull", reader)
        tool.main(["gate", "--repository", "o/r", "--sha", SHA, "--doors", str(path)])
    return out.read_text().split()


def test_the_gate_approves_when_the_switch_is_on_and_the_verdict_holds(
    tmp_path, monkeypatch
):
    on = (ROOT / "doors.toml").read_text().replace("enabled = false", "enabled = true")
    good = lambda *a: (pull(), AUTHORS, status())
    assert gate_outputs(tmp_path, monkeypatch, [(on, good)]) == ["auto=true"]


def test_the_gate_approves_when_the_switch_is_on_and_the_verdict_holds_detects_violation(
    tmp_path, monkeypatch
):
    text = (ROOT / "doors.toml").read_text()
    assert "enabled = false" in text, "the switch is off in the repository"
    on = text.replace("enabled = false", "enabled = true")

    def broken(*a):
        raise OSError("down")

    good = lambda *a: (pull(), AUTHORS, status())
    steps = [
        (on, broken),
        (text, good),
        (None, good),
        (on, lambda *a: (pull(), AUTHORS, status("failure"))),
    ]
    assert gate_outputs(tmp_path, monkeypatch, steps) == ["auto=false"] * 4


def test_a_forgotten_object_goes_to_the_maintainer():
    assert reasons({"u": one(["forget"])}) == ["forget"]


def test_a_forgotten_object_goes_to_the_maintainer_detects_violation():
    assert reasons({"u": one(["no-op"])}) == []


def run_command(tmp_path, monkeypatch, units_text, plan_text, *extra):
    """The verdict the command writes for the workflow, from files laid out as a run does."""
    (tmp_path / "plans" / "dns").mkdir(parents=True)
    (tmp_path / "plans" / "dns" / "tfplan.json").write_text(plan_text)
    units = tmp_path / "units"
    if units_text is not None:
        units.write_text(units_text)
    output = tmp_path / "output"
    summary = tmp_path / "summary"
    monkeypatch.setenv("GITHUB_OUTPUT", str(output))
    argv = ["classify", "--json-dir", str(tmp_path / "plans"), "--units", str(units)]
    assert tool.main([*argv, "--summary", str(summary), *extra]) == 0
    return output.read_text(), summary.read_text() if summary.exists() else ""


def test_the_command_writes_the_verdict_the_workflow_reads(tmp_path, monkeypatch):
    output, summary = run_command(
        tmp_path,
        monkeypatch,
        "dns\n",
        json.dumps(one(["update"])),
        "--changed-from",
        "HEAD",
    )
    assert output == "clear=true\n"
    assert "may approve this apply itself" in summary


def test_the_command_writes_the_verdict_the_workflow_reads_detects_violation(
    tmp_path, monkeypatch
):
    # A door, a list of units that cannot be read, and doors that cannot be read each
    # leave the verdict closed: the person approves.
    output, _ = run_command(tmp_path, monkeypatch, "dns\n", json.dumps(one(["delete"])))
    assert output == "clear=false\n"
    output, _ = run_command(
        tmp_path / "a", monkeypatch, None, json.dumps(one(["update"]))
    )
    assert output == "clear=false\n"
    output, _ = run_command(
        tmp_path / "b",
        monkeypatch,
        "dns\n",
        json.dumps(one(["update"])),
        "--doors",
        str(tmp_path / "missing.toml"),
    )
    assert output == "clear=false\n"
