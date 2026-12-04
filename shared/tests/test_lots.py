"""The lots of parallel work: templates, close comment, findings, and the status of
the open pull requests (skills/running-a-lot/SKILL.md, skills/judging-a-lot/SKILL.md).

The logic is in mise-tasks/lots/lots_tool.py, a function of its inputs; each
companion test feeds it a deliberately wrong input.
"""

import subprocess
import sys

import lots_tool as lt
from sysml_model import ROOT, thresholds

TEMPLATES = ROOT / "references" / "templates"


def text(name):
    return (TEMPLATES / name).read_text()


def run_check(root):
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/lots/lots_tool.py"),
            "check",
            "--root",
            str(root),
        ],
        check=False,
        capture_output=True,
        text=True,
    )


def test_lot_templates_carry_required_fields():
    result = run_check(ROOT)
    assert result.returncode == 0, result.stdout + result.stderr


def test_lot_templates_carry_required_fields_detects_violation(tmp_path):
    brief = text("brief.md")
    headings = lt.TEMPLATES["references/templates/brief.md"]
    assert lt.template_faults("brief", brief, headings) == []
    assert lt.template_faults("brief", brief.replace("## Owned paths", ""), headings)
    assert lt.template_faults(
        "brief", brief.replace("## Effort and stop", "## Size"), headings
    )
    body = text("lot-pull-request.md")
    pr_headings = lt.TEMPLATES["references/templates/lot-pull-request.md"]
    assert lt.template_faults("pr", body, pr_headings, lt.COVERAGE_LINE) == []
    without = body.replace(lt.COVERAGE_LINE, "Coverage: none")
    assert lt.template_faults("pr", without, pr_headings, lt.COVERAGE_LINE)
    assert lt.verdict_faults(text("judge-review.md")) == []
    assert lt.verdict_faults("Verdict context: other\n")
    for name in lt.FLOW_POINTERS:
        pointing = (ROOT / name).read_text()
        assert lt.flow_faults(name, pointing) == []
        assert lt.flow_faults(name, pointing.replace(lt.FLOW, "skills/other/SKILL.md"))
    carried = tmp_path / "carried"
    for name in (lt.FLOW, *lt.FLOW_POINTERS):
        (carried / name).parent.mkdir(parents=True, exist_ok=True)
        (carried / name).write_text((ROOT / name).read_text())
    assert lt.flow_repository_faults(carried) == []
    assert lt.flow_repository_faults(tmp_path / "carries-none") == []
    (carried / "roles/reviewer.md").unlink()
    assert any("reviewer.md: missing" in f for f in lt.flow_repository_faults(carried))
    (carried / lt.FLOW).unlink()
    assert any("lead nowhere" in f for f in lt.flow_repository_faults(carried))
    (tmp_path / "references" / "templates").mkdir(parents=True)
    (tmp_path / "references" / "templates" / "brief.md").write_text(
        brief.replace("## Effort and stop", "")
    )
    result = run_check(tmp_path)
    assert result.returncode == 1
    assert "add the heading '## Effort and stop'" in result.stdout


def test_lot_close_comment_well_formed():
    assert lt.close_comment_faults(text("lot-close-comment.md")) == []
    assert lt.cost_totals([text("lot-close-comment.md")])["lots"] == 1


def test_lot_close_comment_well_formed_detects_violation():
    good = text("lot-close-comment.md")
    assert lt.close_comment_faults("no block")
    assert lt.close_comment_faults(good.replace("rework_rounds: 0\n", ""))
    assert lt.close_comment_faults(
        good.replace("rework_rounds: 0", "rework_rounds: many")
    )
    assert lt.close_comment_faults(
        good.replace("rework_rounds: 0", "rework_rounds: 0\nnote: 1")
    )
    assert lt.close_comment_faults(
        good.replace("tokens_judge: 0", "tokens_judge: /home/x")
    )
    totals = lt.cost_totals(
        [good.replace("rework_rounds: 0", "rework_rounds: 2")] * 2 + ["bad"]
    )
    assert (totals["lots"], totals["not_well_formed"], totals["rework_rounds"]) == (
        2,
        1,
        4,
    )


def test_findings_carry_type_location_and_scenario():
    examples = lt.example_findings(text("judge-review.md"))
    assert len(examples) == 3
    assert not [f for e in examples for f in lt.finding_faults(e)]


def test_findings_carry_type_location_and_scenario_detects_violation():
    good = "blocking a/b.py:3 the check passes when the input is empty"
    assert lt.finding_faults(good) == []
    assert lt.finding_faults("maybe a/b.py:3 when empty")
    assert lt.finding_faults("blocking a/b.py the check passes when empty")
    assert lt.finding_faults("blocking a/b.py:3 this is wrong")
    assert lt.finding_faults("note a/b.py:3")


def pr(number, base="main", draft=False, files=(), rollup=()):
    return {
        "number": number,
        "isDraft": draft,
        "baseRefName": base,
        "files": [{"path": f} for f in files],
        "statusCheckRollup": list(rollup),
    }


PASSING = {"name": "reuse", "conclusion": "SUCCESS", "status": "COMPLETED"}
FAILING = {
    "name": "check",
    "conclusion": "FAILURE",
    "status": "COMPLETED",
    "detailsUrl": "https://example.test/1",
}


def verdict(state):
    return {"context": lt.VERDICT_CONTEXT, "state": state}


def test_lots_status_lists_failing_checks():
    rows = lt.status_rows([pr(7, rollup=[PASSING])])
    assert rows == [(7, "ready", "main", "1 pass, 0 pending, 0 fail", "", "none")]


def test_lots_status_lists_failing_checks_detects_violation():
    rows = lt.status_rows([pr(7, rollup=[FAILING, PASSING, verdict("FAILURE")])])
    assert rows == [
        (
            7,
            "findings",
            "main",
            "1 pass, 0 pending, 1 fail",
            "check https://example.test/1",
            "failure",
        )
    ]
    states = {
        "draft": pr(1, draft=True),
        "ready": pr(2),
        "in-review": pr(3, rollup=[verdict("PENDING")]),
        "findings": pr(4, rollup=[verdict("FAILURE")]),
        "approved": pr(5, rollup=[verdict("SUCCESS")]),
    }
    assert {name: lt.pr_state(p) for name, p in states.items()} == {
        n: n for n in states
    }
    # The rollup is the checks and statuses of the current head only: an older
    # commit that carried success leaves a head without a status, not judged.
    proof = {"context": lt.PROOF_CONTEXT, "state": "FAILURE"}
    counted = lt.status_rows([pr(9, rollup=[PASSING, proof, verdict("PENDING")])])
    assert counted[0][3:5] == ("1 pass, 0 pending, 0 fail", ""), "proof is no check"
    assert lt.status_rows([pr(9, rollup=[PASSING])])[0][5] == "none"
    assert lt.pr_state(pr(9, rollup=[PASSING])) == "ready"


def test_open_lots_do_not_change_the_same_file():
    assert lt.shared_files([pr(1, files=["a"]), pr(2, files=["b"])]) == []


def test_open_lots_do_not_change_the_same_file_detects_violation():
    one, two = pr(1, files=["a", "b"]), pr(2, files=["b", "c"])
    assert lt.shared_files([one, two]) == [(1, 2, "b")]
    assert lt.shared_files([one, pr(3, base="wave", files=["b"])]) == []


def test_lots_ready_not_merged_within_limit(model):
    values = thresholds(model)["lotsReadyNotMergedWithinLimit"]
    assert all(unit is None for _, unit in values.values()), "counts have no unit"
    assert {name: int(value) for name, (value, _) in values.items()} == lt.LIMITS
    assert lt.capacity_faults([pr(1, draft=True), pr(2)]) == []


def test_lots_ready_not_merged_within_limit_detects_violation():
    limits = {"maxReadyNotMerged": 1}
    assert lt.capacity_faults([pr(1, draft=True), pr(2)], limits) == []
    drafts = [pr(n, draft=True) for n in range(1, 40)]
    assert lt.capacity_faults(drafts, limits) == [], (
        "lots being written have no ceiling"
    )
    waiting = lt.capacity_faults([pr(1), pr(2)], limits)
    assert "judge, fix and merge before launching" in waiting[0]
