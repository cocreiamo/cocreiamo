"""A failed scheduled run opens or updates one work record (skills/scheduling-checks).

Two things are checked: the task that writes the record, run with stand-ins for `gh`, and the
guard that every scheduled workflow of the repository calls the one reusable workflow that
opens it, whatever else it does.
"""

import base64
import re

import work_tool as wt
from standins import StandIns
from sysml_model import ROOT
from workflow_guards import check_directory, faults_of

REPOSITORY = ROOT.parent
TASK = ROOT / "mise-tasks" / "work" / "report-failed-run"
REUSABLE = REPOSITORY / ".github" / "workflows" / "scheduled-failure.yml"
RUN = "https://github.example/o/r/actions/runs/7"

GOOD_SCHEDULED = """name: Nightly
on:
  schedule:
    - cron: "17 4 * * *"
permissions: {}
jobs:
  check:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - run: echo hello
  other:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - run: echo hello
  failed-run:
    needs: [check, other]
    if: ${{ always() && github.event_name == 'schedule' && contains(needs.*.result, 'failure') }}
    permissions:
      actions: read
      contents: read
      pull-requests: read
    uses: ./.github/workflows/scheduled-failure.yml
"""


def tool(tmp_path, existing_pr=None, branch_text=None):
    """The stand-ins of `gh`: the failed job of the run, the open pull requests, and the text of
    the record on the branch of an open one."""
    stand = StandIns(tmp_path)
    content = base64.b64encode((branch_text or "").encode()).decode()
    pr = existing_pr or ""
    stand.add(
        "gh",
        f"""case "$1 $2" in
"api repos/o/r/actions/runs/7/jobs") echo "Plan of every unit (Run the plan)";;
"pr list") echo '{pr}' ;;
"api repos/o/r/contents/"*) echo '{content}' ;;
esac""",
    )
    return stand


def report(stand, tmp_path, workflow="Nightly check"):
    output = tmp_path / "output"
    result = stand.run(
        ["bash", TASK],
        cwd=tmp_path,
        GITHUB_REPOSITORY="o/r",
        GITHUB_RUN_ID="7",
        GITHUB_WORKFLOW=workflow,
        GITHUB_SERVER_URL="https://github.example",
        GITHUB_OUTPUT=str(output),
    )
    assert result.returncode == 0, result.stderr
    fields = dict(line.split("=", 1) for line in output.read_text().splitlines())
    return fields


def records(tmp_path):
    return sorted((tmp_path / "work").glob("*.md"))


def case_opens_a_record(tmp_path):
    fields = report(tool(tmp_path), tmp_path)
    (record,) = records(tmp_path)
    text = record.read_text()
    assert wt.record_faults(record.stem, text) == []
    assert fields["record"] == f"work/{record.name}"
    assert fields["branch"].startswith("failed-run/nightly-check-")
    assert "Plan of every unit (Run the plan)" in text, "names what failed"
    assert RUN in text, "links the run"
    assert 'source: "scheduled-run:nightly-check"' in text


def case_open_pull_request(tmp_path):
    first = tool(tmp_path)
    report(first, tmp_path)
    (record,) = records(tmp_path)
    before = record.read_text()
    record.unlink()
    pr = '{"number":3,"headRefName":"failed-run/nightly-check-2026-01-02"}'
    stand = tool(tmp_path, existing_pr=pr, branch_text=before)
    fields = report(stand, tmp_path)
    (updated,) = records(tmp_path)
    assert fields["branch"] == "failed-run/nightly-check-2026-01-02"
    assert updated.name.startswith("2026-01-02-"), "the name of the branch's day"
    assert updated.read_text().startswith(before.rstrip("\n"))
    assert updated.read_text().count(RUN) == before.count(RUN) + 1


def case_record_open_on_main(tmp_path):
    report(tool(tmp_path), tmp_path)
    (record,) = records(tmp_path)
    old = record.parent / "2025-05-05-scheduled-run-nightly-check-failed.md"
    old.write_text(
        re.sub(r'created: "[^"]*"', 'created: "2025-05-05"', record.read_text())
    )
    record.unlink()
    report(tool(tmp_path), tmp_path)
    assert records(tmp_path) == [old], "no second record"
    assert old.read_text().count(RUN) == 3, "one more line in the Log"
    assert wt.record_faults(old.stem, old.read_text()) == []


def case_closed_record(tmp_path):
    report(tool(tmp_path), tmp_path)
    (record,) = records(tmp_path)
    old = record.parent / "2025-05-05-scheduled-run-nightly-check-failed.md"
    old.write_text(
        record.read_text()
        .replace("state: open", "state: done")
        .replace(record.stem[:10], "2025-05-05")
    )
    record.unlink()
    report(tool(tmp_path), tmp_path)
    assert len(records(tmp_path)) == 2


def case_no_memory_leaves_two_records(tmp_path):
    # Two failures of a workflow with no memory of the first would leave two records.
    report(tool(tmp_path), tmp_path)
    (record,) = records(tmp_path)
    kept = record.read_text()
    other = record.parent / "2025-05-05-other-record.md"
    other.write_text(kept.replace("scheduled-run:nightly-check", "scheduled-run:x"))
    record.unlink()
    report(tool(tmp_path), tmp_path)
    assert len(records(tmp_path)) == 2, "a record of another source is not updated"
    assert other.read_text().count(RUN) == kept.count(RUN)


# ---- the guard: every scheduled workflow reports its failure ------------------------------


def case_guard_passes():
    assert check_directory(REPOSITORY, "scheduledFailure") == []
    assert faults_of("scheduledFailure", "nightly.yml", GOOD_SCHEDULED) == []
    unscheduled = GOOD_SCHEDULED.replace("schedule:", "push:", 1).replace(
        '    - cron: "17 4 * * *"\n', ""
    )
    unscheduled = re.sub(r"  failed-run:.*", "", unscheduled, flags=re.DOTALL)
    assert faults_of("scheduledFailure", "plain.yml", unscheduled) == []
    assert REUSABLE.is_file()
    assert "workflow_call:" in REUSABLE.read_text()


def case_guard_detects_violation():
    without = re.sub(r"  failed-run:.*", "", GOOD_SCHEDULED, flags=re.DOTALL)
    assert faults_of("scheduledFailure", "nightly.yml", without)
    for broken in (
        GOOD_SCHEDULED.replace("needs: [check, other]", "needs: [check]"),
        GOOD_SCHEDULED.replace("always() && ", ""),
        GOOD_SCHEDULED.replace("github.event_name == 'schedule' && ", ""),
        GOOD_SCHEDULED.replace("'failure'", "'success'"),
        GOOD_SCHEDULED.replace("scheduled-failure.yml", "something-else.yml"),
    ):
        assert faults_of("scheduledFailure", "nightly.yml", broken), broken
    real = (REPOSITORY / ".github" / "workflows" / "weekly.yml").read_text()
    assert faults_of(
        "scheduledFailure", "weekly.yml", real.replace("scheduled-failure.yml", "x.yml")
    )


def test_a_failed_scheduled_run_opens_or_updates_one_work_record(tmp_path):
    for number, case in enumerate(
        (
            case_opens_a_record,
            case_open_pull_request,
            case_record_open_on_main,
            case_closed_record,
        )
    ):
        folder = tmp_path / str(number)
        folder.mkdir()
        case(folder)
    case_guard_passes()


def test_a_failed_scheduled_run_opens_or_updates_one_work_record_detects_violation(
    tmp_path,
):
    case_no_memory_leaves_two_records(tmp_path)
    case_guard_detects_violation()
