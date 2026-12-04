"""Dates written in files become work records (mise-tasks/due/due_scan.py, mise-tasks/work/work_tool.py).

The logic is a function of its inputs, the clock included; each companion test feeds it a
deliberately wrong input. The scan runs over repositories made in a temporary directory.
"""

import subprocess
import sys
from datetime import date

import due_scan as ds
import work_tool as wt
from sysml_model import ROOT

TODAY = date(2026, 12, 3)
WORKFLOW = ROOT.parent / ".github" / "workflows" / "due.yml"

DEADLINES = """\
# Deadlines. A comment line.
- what: domain 1, registered at a registrar, auto-renew
  tenant: hidden-quartz
  expires: 2026-12-26
  renew: check that the renewal happened
- what: a token with no near end
  expires: 2027-10-29
  renew: rotate it
"""
ROTATIONS = """\
- what: signing key of an App
  rotated: 2026-06-01
  every: 6 months
  renew: generate a new key
"""
DISPENSATIONS = """\
# Dispensations

- **Old base image** is kept for the legacy build. Ends: 2026-12-20
- A dispensation with no end is no one's concern here.
"""
FLAKY = """\
[[flaky]]
test = "tests/test_x.py::test_y"
evidence = "failed 3 of 40 runs"
work-item = "2026-12-01-fix-the-race"
registered = "2026-12-01"
expires = "2026-12-08"
"""


WAITS = (
    "## Description\n\nWhen: 2026-11-04-gate\n\n## Log\n\n- 2026-11-03T00:00Z opened\n"
)


def record(
    stem="2026-12-01-a-record",
    state="open",
    extra="",
    body="## Description\n\nDo it.\n\n## Log\n\n- 2026-12-01T00:00Z opened\n",
):
    return stem, (
        f"---\ntype: work-item\nstate: {state}\nowner: platform\n"
        'author: platform / instance-1 (sonnet) from .github\ncreated: "'
        + stem[:10]
        + f'"\nsatisfies: none\nsatisfies-reason: "none"\n{extra}links: []\ntouches: []\n---\n\n# A record\n\n{body}'
    )


def make_repo(tmp_path, files=None, records=()):
    (tmp_path / "work").mkdir()
    for name, text in (files or {}).items():
        path = tmp_path / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
    for stem, text in records:
        (tmp_path / "work" / f"{stem}.md").write_text(text)
    return tmp_path


def write_scan(root, today=TODAY, config=None):
    made = ds.scan(root, config or {}, today)
    for stem, text in made:
        (root / "work" / f"{stem}.md").write_text(text)
    return made


def sources_of(made):
    return sorted(wt.parse(text)[0]["source"] for _, text in made)


# ---- dueDatesBecomeWorkItems ---------------------------------------------------


def test_due_dates_become_work_items(tmp_path):
    root = make_repo(
        tmp_path,
        {
            "deadlines.yaml": DEADLINES,
            "rotations.yaml": ROTATIONS,
            "strategy/dispensations.md": DISPENSATIONS,
            "tests/flaky.toml": FLAKY,
        },
        [
            record("2026-11-01-late", extra='due: "2026-11-20"\n'),
            record("2026-11-02-later", "future", extra='due: "2026-12-10"\n'),
            record("2026-11-03-waits", "future", body=WAITS),
            record("2026-11-04-gate", "done"),
        ],
    )
    made = write_scan(root)
    assert sources_of(made) == [
        "deadline:domain-1-registered-at-a-registrar-auto-renew-hidden-quartz:2026-12-26",
        "dispensation:old-base-image-is-kept-for-the-legacy-build:2026-12-20",
        "due:2026-11-02-later:2026-12-10",
        "flaky:tests-test-x-py-test-y:2026-12-08",
        "overdue:2026-11-01-late:2026-11-20",
        "rotation:signing-key-of-an-app:2026-12-01",
        "when:2026-11-03-waits",
    ]
    assert wt.records_faults(wt.read_records(root)) == [], "every record is well formed"
    kinds = {
        wt.parse(t)[0]["source"].split(":")[0]: wt.parse(t)[0]["type"] for _, t in made
    }
    assert kinds["overdue"] == "problem-report"
    assert kinds["rotation"] == "problem-report", "its date has passed"
    assert kinds["deadline"] == "work-item"


def test_due_dates_become_work_items_detects_violation(tmp_path):
    root = make_repo(
        tmp_path,
        {"deadlines.yaml": DEADLINES.replace("2026-12-26", "2027-03-01")},
        [record("2026-11-03-waits", "future", body=WAITS)],
    )
    assert write_scan(root) == [], "nothing is within 30 days, the gate is not named"
    assert ds.scan(root, {"deadlines": {"lead-days": 120}}, TODAY), "the lead time"
    assert not ds.scan(root, {"deadlines": {"enabled": False}}, date(2027, 2, 20))
    (root / "work" / "2026-11-04-gate.md").write_text(
        record("2026-11-04-gate", "open")[1]
    )
    assert write_scan(root) == [], "a gate that is not done opens nothing"


# ---- dueScanIsIdempotent -------------------------------------------------------


def test_due_scan_is_idempotent(tmp_path):
    root = make_repo(tmp_path, {"deadlines.yaml": DEADLINES})
    first = write_scan(root)
    assert len(first) == 1
    assert write_scan(root) == []
    assert write_scan(root, date(2026, 12, 4)) == [], "another day, the same source"
    stem = first[0][0]
    path = root / "work" / f"{stem}.md"
    path.write_text(path.read_text().replace("state: open", "state: done"))
    assert write_scan(root, date(2026, 12, 5)) == [], "a closed record is dealt with"
    assert (
        subprocess.run(
            [
                sys.executable,
                "-I",
                str(ROOT / "mise-tasks/due/due_scan.py"),
                "--root",
                str(root),
            ],
            check=False,
            capture_output=True,
            text=True,
        ).returncode
        == 0
    )


def test_due_scan_is_idempotent_detects_violation(tmp_path):
    root = make_repo(tmp_path, {"deadlines.yaml": DEADLINES})
    write_scan(root)
    moved = DEADLINES.replace("2026-12-26", "2026-12-27")
    (root / "deadlines.yaml").write_text(moved)
    assert len(write_scan(root)) == 1, "a date that moves is a new occurrence"
    assert not write_scan(root, config={"lead-days": 0}), "the lead time is a parameter"
    stems = [stem for stem, _ in wt.read_records(root)]
    assert len(stems) == len(set(stems)) == 2


# ---- closedRecurringRecordGetsItsNextOccurrence ----------------------------------------


def test_closed_recurring_record_gets_its_next_occurrence(tmp_path):
    stem, text = record(
        "2026-09-01-rotate-the-key", "done", extra='due: "2026-12-01"\nevery: P3M\n'
    )
    root = make_repo(tmp_path, records=[(stem, text)])
    made = wt.next_records(wt.read_records(root), TODAY)
    assert len(made) == 1
    fields = wt.parse(made[0][1])[0]
    assert fields["due"] == "2027-03-01", "counted from the due date"
    assert fields["every"] == "P3M"
    assert fields["state"] == "open"
    assert fields["source"] == f"next:{stem}"
    assert wt.record_faults(made[0][0], made[0][1]) == []
    assert "Do it." in made[0][1]
    done = subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/work/work_tool.py"),
            "next",
            "--root",
            str(root),
            "--today",
            "2026-12-03",
        ],
        check=False,
        capture_output=True,
        text=True,
    )
    assert done.returncode == 0, done.stderr
    assert wt.next_records(wt.read_records(root), TODAY) == [], "written once"
    assert wt.add_every(date(2026, 1, 31), "1 month") == date(2026, 2, 28)
    assert wt.add_every(date(2026, 11, 30), "P1Y2M") == date(2028, 1, 30)
    assert wt.add_every(date(2026, 12, 3), "2 weeks") == date(2026, 12, 17)


def test_closed_recurring_record_gets_its_next_occurrence_detects_violation(tmp_path):
    extra = 'due: "2026-12-01"\nevery: P3M\n'
    for state in ("open", "dropped", "in-progress"):
        records = [record("2026-09-01-rotate-the-key", state, extra=extra)]
        assert wt.next_records(records, TODAY) == [], state
    assert wt.next_records([record("2026-09-01-x", "done")], TODAY) == [], "no every"
    assert (
        wt.next_records([record("2026-09-01-x", "done", extra="every: P3M\n")], TODAY)
        == []
    )
    chain = [record("2026-09-01-x", "done", extra=extra)]
    ((name, text),) = wt.next_records(chain, TODAY)
    closed = text.replace("state: open", "state: done")
    (again,) = wt.next_records(chain + [(name, closed)], date(2027, 3, 2))
    assert wt.parse(again[1])[0]["due"] == "2027-06-01", "the chain goes on"


# ---- workDueAndEveryAreValid ---------------------------------------------------


def test_work_due_and_every_are_valid():
    for good in (
        "P3M",
        "P1Y",
        "P2W",
        "P10D",
        "3 months",
        "1 year",
        "10 days",
        "1 week",
    ):
        stem, text = record(extra=f'due: "2026-12-26"\nevery: "{good}"\n')
        assert wt.record_faults(stem, text) == [], good
    result = subprocess.run(
        [sys.executable, "-I", str(ROOT / "mise-tasks/work/work_tool.py"), "check"],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stderr


def test_work_due_and_every_are_valid_detects_violation():
    for extra in (
        'due: "26/12/2026"\n',
        'due: "2026-02-30"\n',
        'due: "2026-12-26"\nevery: soon\n',
        'due: "2026-12-26"\nevery: P0D\n',
        'due: "2026-12-26"\nevery: PT5M\n',
        "every: P3M\n",
        'source: ""\n',
    ):
        stem, text = record(extra=extra)
        assert wt.record_faults(stem, text), extra


# ---- dueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten -------------------------


def workflow_faults(text):
    """The faults of the workflow: text analysis, so that no parser is needed."""
    faults = []
    if "secrets.DUE_SCAN_TOKEN || github.token" not in text:
        faults.append("the caller's token is not used")
    if "git push" in text or "git commit" in text:
        faults.append("a commit made on the runner is not signed: use the API")
    if "contents/" not in text or "-X PUT" not in text:
        faults.append("the files are not committed through the API")
    if text.count("gh pr create") != 1:
        faults.append("not exactly one place that opens a pull request")
    nothing = text.find("-eq 0 ]; then")
    first_write = min(
        (i for i in (text.find("git/refs"), text.find("gh pr create")) if i >= 0),
        default=-1,
    )
    if nothing < 0 or "exit 0" not in text[nothing : nothing + 200]:
        faults.append("no early exit when nothing is new")
    elif first_write < nothing:
        faults.append(
            "a branch or a pull request is made before the check of nothing new"
        )
    if "gh pr list --state open" not in text or "due/scan-" not in text:
        faults.append("an open pull request of the scan is not looked for")
    if "gh pr edit" not in text:
        faults.append("an open pull request is not updated")
    if "gh pr comment" in text or "gh issue" in text:
        faults.append("it makes noise outside the one pull request")
    return faults


def test_due_scan_workflow_opens_one_pull_request_only_when_records_are_written():
    assert workflow_faults(WORKFLOW.read_text()) == []


def test_due_scan_workflow_opens_one_pull_request_only_when_records_are_written_detects_violation():
    good = WORKFLOW.read_text()
    assert workflow_faults(good) == []
    assert workflow_faults(good.replace("secrets.DUE_SCAN_TOKEN || ", ""))
    assert workflow_faults(good.replace("gh api ", "git push # "))
    assert workflow_faults(good.replace("-eq 0 ]; then", "-eq 99 ]; then"))
    assert workflow_faults(good.replace("gh pr edit", "gh pr comment"))
    assert workflow_faults(good + "\n gh pr create\n")
    assert workflow_faults(good.replace("due/scan-", "x/"))
    moved = good.replace(
        'if [ "${#files[@]}" -eq 0 ]; then',
        'gh api repos/x/git/refs\n          if [ "${#files[@]}" -eq 0 ]; then',
    )
    assert workflow_faults(moved)
