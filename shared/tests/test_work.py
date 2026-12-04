"""Work records, the claim and the trailer of authorship
(skills/working-modes/SKILL.md, memory/README.md).

The logic is in mise-tasks/work/work_tool.py, a function of its inputs; each companion test
feeds it a deliberately wrong input. The claim runs against a repository and a remote made
in a temporary directory, never against the real remote.
"""

import subprocess
import sys
from datetime import UTC, datetime

import pytest
import work_tool as wt
from sysml_model import ROOT

GOOD = """---
type: work-item
state: open
owner: platform
assignee:
author: platform / instance-1 (sonnet) from .github
created: "2026-12-03"
priority: high
links: []
touches: []
---

# A title

## Description

Text.

## Log

- 2026-12-03T00:00Z opened
"""
STEM = "2026-12-03-a-title"
WHO = "platform / instance-1 (sonnet)"
NOW = datetime(2026, 12, 3, 10, 0, tzinfo=UTC)


def run_task(*args):
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks" / "work" / "work_tool.py"),
            *args,
        ],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


# ---- workRecordsWellFormed --------------------------------------------------------


def test_work_records_well_formed():
    result = run_task("check")
    assert result.returncode == 0, result.stdout + result.stderr
    template = (ROOT / "references" / "templates" / "work-record.md").read_text()
    assert wt.record_faults("2026-12-03-title", template) == []
    # the formatter wraps a one-path list that passes 80 characters over three lines
    path = "mise-tasks/work/a/long/path/to/a/file/that/passes/eighty/characters.py"
    wrapped = GOOD.replace("touches: []", f'touches:\n  [\n    "{path}",\n  ]')
    assert wt.record_faults(STEM, wrapped) == []
    assert wt.parse(wrapped)[0]["touches"] == [path]


def test_work_records_well_formed_detects_violation():
    assert wt.record_faults(STEM, GOOD) == []
    assert wt.record_faults("Bad_Name", GOOD)
    assert wt.record_faults(STEM, GOOD.replace("type: work-item", "type: task"))
    assert wt.record_faults(STEM, GOOD.replace("state: open", "state: closed"))
    assert wt.record_faults(STEM, GOOD.replace("owner: platform\n", ""))
    assert wt.record_faults(STEM, GOOD.replace('2026-12-03"', '2026-12-04"'))
    assert wt.record_faults(STEM, GOOD.replace("priority: high", "priority: urgent"))
    assert wt.record_faults(STEM, GOOD.replace("touches: []", "tuches: []"))
    assert wt.record_faults(STEM, GOOD.replace("touches: []", "outcome: output"))
    assert not wt.record_faults(
        STEM, GOOD.replace("touches: []", "outcome: record\ntarget: anima")
    )
    assert not wt.record_faults(STEM, GOOD.replace("state: open", "state: future"))
    assert wt.record_faults(STEM, GOOD.replace("## Description", "## Text"))
    assert wt.record_faults(STEM, GOOD.replace("## Log", "## History"))
    assert wt.record_faults(STEM, GOOD + "\n## Notes\n")
    assert wt.record_faults(STEM, "no front matter")
    progress = GOOD.replace("state: open", "state: in-progress")
    assert wt.record_faults(STEM, progress)
    assert not wt.record_faults(STEM, progress.replace("assignee:", f"assignee: {WHO}"))
    assert wt.record_faults(STEM, GOOD.replace("assignee:", f"assignee: {WHO}"))
    problem = GOOD.replace("work-item", "problem-report")
    assert wt.record_faults(STEM, problem)
    assert not wt.record_faults(
        STEM, problem.replace("## Log", "## Evidence\n\nx\n\n## Log")
    )


# ---- anIntegrationAnomalyNamesItsInterface -----------------------------------------

ANOMALY = (
    GOOD.replace("work-item", "problem-report")
    .replace("touches: []", "touches: []\nintegration: sites/page-contract")
    .replace(
        "## Log",
        "## Evidence\n\nx\n\n## Interface\n\nSites expected a page, got none.\n\n## Log",
    )
)


def test_an_integration_anomaly_names_its_interface():
    assert wt.record_faults(STEM, ANOMALY) == []


def test_an_integration_anomaly_names_its_interface_detects_violation():
    assert wt.record_faults(STEM, ANOMALY.replace("## Interface", "## Other"))
    assert wt.record_faults(STEM, ANOMALY.replace("sites/page-contract", "Sites"))
    assert wt.record_faults(STEM, ANOMALY.replace("problem-report", "work-item"))
    assert wt.record_faults(
        STEM, ANOMALY.replace("Sites expected a page, got none.\n\n", "")
    )


# ---- workIndexEqualsGeneratorOutput ------------------------------------------------


def test_work_index_equals_generator_output():
    # The one backlog of the monorepo is work/ at its root: every record is well formed and
    # no index is committed.
    result = run_task("index", "--check", "--root", str(ROOT.parent))
    assert result.returncode == 0, result.stdout + result.stderr


def test_work_index_equals_generator_output_detects_violation():
    records = [
        (STEM, GOOD),
        (
            "2026-12-02-b",
            GOOD.replace("open", "done")
            .replace("A title", "B")
            .replace("2026-12-03", "2026-12-02"),
        ),
    ]
    expected = wt.index_text(records)
    assert wt.index_faults(records, tracked=False) == []
    assert wt.index_faults(records, tracked=True)
    assert wt.index_faults([(STEM, GOOD.replace("open", "nonsense"))], tracked=False)
    assert expected.index("## Open") < expected.index("## Done")
    assert "[A title](2026-12-03-a-title.md)" in expected


# ---- workClaimIsAtomicAndNeverForces -----------------------------------------------


def git(path, *args):
    return subprocess.run(
        ["git", "-C", str(path), *args], check=True, capture_output=True, text=True
    )


@pytest.fixture
def remote(tmp_path, monkeypatch):
    """A bare remote with the record on main, and two clones of it."""
    config = tmp_path / "gitconfig"
    config.write_text(
        "[user]\n\tname = Test\n\temail = test@example.invalid\n"
        "[commit]\n\tgpgsign = false\n[init]\n\tdefaultBranch = main\n"
    )
    for key in ("GIT_CONFIG_GLOBAL", "GIT_CONFIG_SYSTEM"):
        monkeypatch.setenv(key, str(config))
    bare = tmp_path / "remote.git"
    subprocess.run(
        ["git", "init", "--bare", str(bare)], check=True, capture_output=True
    )
    first = tmp_path / "first"
    subprocess.run(
        ["git", "clone", str(bare), str(first)], check=True, capture_output=True
    )
    (first / "work").mkdir()
    (first / "work" / f"{STEM}.md").write_text(GOOD)
    git(first, "add", ".")
    git(first, "commit", "-m", "chore: add a record")
    git(first, "push", "origin", "main")
    second = tmp_path / "second"
    subprocess.run(
        ["git", "clone", str(bare), str(second)], check=True, capture_output=True
    )
    return first, second, bare


def test_work_claim_is_atomic_and_never_forces(remote):
    first, second, bare = remote
    status, message = wt.claim(first, STEM, WHO, NOW)
    assert status == 0, message
    claimed = git(bare, "show", f"work/{STEM}:work/{STEM}.md").stdout
    assert "state: in-progress" in claimed and f"assignee: {WHO}" in claimed
    assert f"claimed by {WHO}" in claimed
    assert not wt.record_faults(STEM, claimed)
    assert (
        f"Authored-By: {WHO}"
        in git(bare, "log", "-1", "--format=%B", f"work/{STEM}").stdout
    )
    # The second claim of the same record is refused, and nothing is forced.
    status, message = wt.claim(second, STEM, "platform / instance-2 (sonnet)", NOW)
    assert status == 1 and "taken" in message
    command = wt.push_command(f"work/{STEM}")
    assert not [a for a in command if a.startswith(("-f", "--force", "+", "--delete"))]
    assert not any(a.startswith("+") for a in command[-1:])
    # A push that reaches the remote after the first, from another commit, is rejected.
    git(
        second,
        "worktree",
        "add",
        "-b",
        f"work/{STEM}",
        str(second / ".cache" / "w"),
        "origin/main",
    )
    other = second / ".cache" / "w"
    (other / "work" / f"{STEM}.md").write_text(GOOD + "- other claim\n")
    git(other, "commit", "-am", "chore(work): claim a record")
    late = subprocess.run(
        ["git", "-C", str(other), *command], check=False, capture_output=True, text=True
    )
    assert late.returncode != 0


def test_work_claim_is_atomic_and_never_forces_detects_violation(remote):
    first, _, _ = remote
    assert wt.claim(first, STEM, "not an assignee", NOW)[0] == 2
    assert wt.claim(first, "2026-12-03-missing", WHO, NOW)[0] == 1
    status, message = wt.claim(first, STEM, WHO, NOW)
    assert status == 0, message
    # The record is no longer open on its branch; a claim of what is not open is refused.
    git(
        first,
        "worktree",
        "add",
        "-b",
        "other",
        str(first / ".cache" / "o"),
        f"work/{STEM}",
    )
    assert "in-progress" in (first / ".cache" / "o" / "work" / f"{STEM}.md").read_text()
    assert wt.claimed_text(GOOD, WHO, NOW).count("claimed by") == 1
    assert wt.push_command("work/x") != ["push", "--force"]


# ---- commitCarriesAuthoredByTrailer ----------------------------------------------------


def test_commit_carries_authored_by_trailer():
    assert wt.trailer_faults(f"feat: x\n\nAuthored-By: {WHO}\n") == []
    assert wt.trailer_faults("feat: x\n\nAssisted-By: platform (sonnet)\n") == []
    # Warning mode: without --strict the task reports and exits 0.
    result = run_task("trailers", "--base", "HEAD")
    assert result.returncode == 0, result.stderr


def test_commit_carries_authored_by_trailer_detects_violation():
    assert wt.trailer_faults("feat: x\n")
    assert wt.trailer_faults("feat: x\n\nAuthored-By: someone\n")
    assert wt.trailer_faults("feat: x\n\nAssisted-By: platform / run-1 (sonnet)\n")
    assert wt.trailer_faults(
        f"x\n\nAuthored-By: {WHO}\nAssisted-By: platform (sonnet)\n"
    )
    assert wt.trailer_faults("feat: x\n\nAuthored-By: Enabling / i (sonnet)\n")
    assert wt.trailer_faults(f"x\n\nAuthored-By: {WHO}\nAuthored-By: {WHO}\n")
    assert wt.trailer_faults("x\n\nAuthored-by: platform / i (sonnet)\n")
