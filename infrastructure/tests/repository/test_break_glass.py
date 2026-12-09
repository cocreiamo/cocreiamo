"""The break-glass of the owners: the code that declares it, the daily check of its use and its drill.

The decisions are 2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners and
2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools.
"""

import json
import re
from datetime import UTC, datetime
from pathlib import Path

import break_glass
import pytest
import yaml
from sysml_model import ROOT

ALLOWED_MODES = {'"pull_request"', "var.break_glass_bypass_mode"}
ALLOWED_ACTORS = {'"OrganizationAdmin"'}


def code_files(root):
    return sorted(
        p for p in Path(root).rglob("*.tf") if ".cache" not in p.relative_to(root).parts
    )


def bypass_faults(files):
    """The good case is declared and every other is refused: a bypass is written only with the
    owners' role and the mode `pull_request` (or the variable that refuses any other mode), and
    that variable's validation says so. `files` maps a name to its text."""
    faults = []
    for name, text in files.items():
        for value in re.findall(r"^\s*bypass_mode\s*=\s*(.+?)\s*$", text, re.MULTILINE):
            if value not in ALLOWED_MODES:
                faults.append(f"{name}: bypass_mode {value}")
        for block in re.findall(r"bypass_actors\b[^{]*\{(.*?)\n\s*\}", text, re.DOTALL):
            actor = re.search(r"actor_type\s*=\s*(.+?)\s*$", block, re.MULTILINE)
            if not actor or actor.group(1) not in ALLOWED_ACTORS:
                faults.append(f"{name}: a bypass actor that is not the owners' role")
    declared = "\n".join(files.values())
    if 'variable "break_glass_bypass_mode"' in declared and not re.search(
        r'variable "break_glass_bypass_mode".*?condition\s*=\s*var\.break_glass_bypass_mode == "pull_request"',
        declared,
        re.DOTALL,
    ):
        faults.append("the variable of the bypass mode does not refuse any other mode")
    return faults


def test_no_ruleset_of_the_code_bypasses_outside_the_one_declared_way():
    files = {p.name: p.read_text() for p in code_files(ROOT)}
    assert any("bypass_actors" in text for text in files.values()), "no bypass declared"
    assert bypass_faults(files) == []


def test_no_ruleset_of_the_code_bypasses_outside_the_one_declared_way_detects_violation():
    good = (ROOT / "source-control" / "rules.tf").read_text()
    variable = (ROOT / "source-control" / "variables.tf").read_text()
    assert bypass_faults({"a.tf": good, "v.tf": variable}) == []
    always = 'bypass_actors {\n  actor_type = "OrganizationAdmin"\n  bypass_mode = "always"\n}\n'
    assert bypass_faults({"a.tf": always})
    assert bypass_faults({"a.tf": always.replace("always", "exempt")})
    team = 'bypass_actors {\n  actor_type = "Team"\n  bypass_mode = "pull_request"\n}\n'
    assert bypass_faults({"a.tf": team})
    no_actor = 'bypass_actors {\n  bypass_mode = "pull_request"\n}\n'
    assert bypass_faults({"a.tf": no_actor})
    open_variable = variable.replace(
        'var.break_glass_bypass_mode == "pull_request"', "true"
    )
    assert bypass_faults({"a.tf": good, "v.tf": open_variable})


# ---- the daily check of the use ------------------------------------------------------------

NOW = datetime(2026, 12, 10, 5, 0, tzinfo=UTC)
PERSON = "someone-who-must-stay-out-of-the-record"
JUSTIFICATION = "a-reason-that-must-stay-out-of-the-record"


def milliseconds(hours_ago):
    return int((NOW.timestamp() - hours_ago * 3600) * 1000)


def stamp(hours_ago):
    return datetime.fromtimestamp(NOW.timestamp() - hours_ago * 3600, UTC).isoformat()


def inputs(tmp_path, **replace):
    files = {
        "suites-cocreiamo.json": [
            {
                "id": 11,
                "ref": "refs/heads/main",
                "result": "bypass",
                "evaluation_result": "bypass",
                "pushed_at": stamp(3),
                "actor_name": PERSON,
            },
            {"id": 12, "result": "pass", "pushed_at": stamp(2)},
            {"id": 13, "result": "bypass", "pushed_at": stamp(60)},
        ],
        "suites-cocreiamo-private.json": [],
        "audit-protected_branch.policy_override.json": [
            {
                "@timestamp": milliseconds(5),
                "actor": PERSON,
                "repo": "cocreiamo/cocreiamo",
            }
        ],
        "audit-repository_ruleset.create.json": [],
        "audit-repository_ruleset.update.json": [
            {"@timestamp": milliseconds(4), "actor": break_glass.PIPELINE_ACTOR},
            {
                "@timestamp": milliseconds(6),
                "actor": PERSON,
                "repo": "cocreiamo/cocreiamo",
            },
        ],
        "audit-repository_ruleset.destroy.json": [],
        "pam.json": [
            {
                "timestamp": stamp(1),
                "insertId": "abc",
                "protoPayload": {
                    "methodName": break_glass.PAM_PREFIX + "CreateGrant",
                    "resourceName": "organizations/1/locations/global/entitlements/repair-the-pipeline/grants/x",
                    "request": {
                        "justification": {"unstructuredJustification": JUSTIFICATION}
                    },
                    "authenticationInfo": {"principalEmail": PERSON},
                },
            },
            {"timestamp": stamp(1), "protoPayload": {"methodName": "ListGrants"}},
        ],
    }
    files.update(replace)
    for name, content in files.items():
        (tmp_path / name).write_text(json.dumps(content))
    return tmp_path


def test_every_use_of_the_break_glass_opens_a_work_record(tmp_path, monkeypatch):
    found = break_glass.collect(inputs(tmp_path), NOW, 24)
    kinds = [f["kind"] for f in found]
    assert kinds.count("a rule was bypassed") == 1, (
        "the old bypass and the pass are not uses"
    )
    assert "a branch rule was overridden" in kinds
    assert (
        sum(k.startswith("a ruleset was changed outside the pipeline") for k in kinds)
        == 1
    ), "the apply of the pipeline is not a use"
    assert "a grant was requested" in kinds
    assert len(found) == 4

    text = break_glass.record(found, "2026-12-10", "the run")
    assert text.startswith("---\n") and "type: work-item" in text
    assert "the break-glass of the owners was used on 2026-12-10" in text.lower()
    assert PERSON not in text and JUSTIFICATION not in text, "never who or why"
    assert "entitlement repair-the-pipeline" in text

    task = ROOT / "mise-tasks" / "audit" / "check-break-glass"
    assert 'break_glass.py" "$fetched" "$records"' in task.read_text()
    assert break_glass.record([], "2026-12-10", "the run") is None

    workflow = (ROOT.parent / ".github/workflows/break-glass-audit.yml").read_text()
    assert "schedule:" in workflow
    assert "environment: audit-archive" in workflow
    assert "environment: plan" not in workflow
    assert "mise run audit:check-break-glass" in workflow
    assert re.search(r"defaults:\n  run:\n    shell: bash", workflow)
    assert "create-pull-request" in workflow and "sign-commits: true" in workflow

    out = tmp_path / "out"
    monkeypatch.setattr(
        "sys.argv", ["break_glass.py", str(tmp_path), str(out), "--hours", "100000"]
    )
    assert break_glass.main() == 0
    assert len(list(out.glob("*-the-break-glass-of-the-owners-was-used.md"))) == 1


def test_every_use_of_the_break_glass_opens_a_work_record_detects_violation(
    tmp_path, monkeypatch
):
    base = inputs(tmp_path)
    assert break_glass.collect(base, NOW, 24)
    assert break_glass.collect(base, NOW, 1) != break_glass.collect(base, NOW, 24)
    # A source that could not be read is never read as "no use".
    (base / "pam.json").unlink()
    with pytest.raises(ValueError):
        break_glass.collect(base, NOW, 24)
    (base / "pam.json").write_text("{}")
    with pytest.raises(TypeError):
        break_glass.collect(base, NOW, 24)
    (base / "pam.json").write_text("not json")
    with pytest.raises(ValueError):
        break_glass.collect(base, NOW, 24)
    # An entry without the field that dates it fails the run.
    inputs(
        tmp_path, **{"pam.json": [{"protoPayload": {"methodName": "PAMActivateGrant"}}]}
    )
    with pytest.raises(KeyError):
        break_glass.collect(tmp_path, NOW, 24)
    # The command fails, and writes nothing, when a source is missing.
    (tmp_path / "pam.json").unlink()
    out = tmp_path / "x"
    monkeypatch.setattr("sys.argv", ["break_glass.py", str(tmp_path), str(out)])
    assert break_glass.main() == 1
    assert not out.exists()


# ---- the drill ----------------------------------------------------------------------------


def drill_faults(deadlines, runbook):
    faults = []
    drills = [
        d for d in deadlines if "break-glass" in d["what"] and "drill" in d["what"]
    ]
    if len(drills) != 1:
        return [f"{len(drills)} entries of the drill in deadlines.yaml, not one"]
    if (
        "three months" not in drills[0]["renew"]
        or "break-glass.md" not in drills[0]["renew"]
    ):
        faults.append(
            "the entry does not say to repeat every three months nor name the runbook"
        )
    if runbook is None:
        faults.append("no runbook")
    else:
        for need in ("## Drill", "## GitHub", "## Google Cloud", "## After"):
            if need not in runbook:
                faults.append(f"the runbook has no section {need}")
    return faults


def test_the_break_glass_is_drilled_every_quarter():
    deadlines = yaml.safe_load((ROOT / "deadlines.yaml").read_text())
    runbook = ROOT.parent / "architecture" / "runbooks" / "break-glass.md"
    assert (
        drill_faults(deadlines, runbook.read_text() if runbook.exists() else None) == []
    )


def test_the_break_glass_is_drilled_every_quarter_detects_violation():
    entry = {
        "what": "drill of the break-glass of the owners",
        "expires": "2027-03-09",
        "renew": "run it again every three months, runbook break-glass.md",
    }
    book = "## Drill\n## GitHub\n## Google Cloud\n## After\n"
    assert drill_faults([entry], book) == []
    assert drill_faults([], book)
    assert drill_faults([entry, entry], book)
    assert drill_faults([{**entry, "renew": "sometimes"}], book)
    assert drill_faults([entry], None)
    assert drill_faults([entry], book.replace("## GitHub\n", ""))
