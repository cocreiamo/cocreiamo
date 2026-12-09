"""Dates written in files become work records (mise-tasks/due/due_scan.py, mise-tasks/work/work_tool.py).

The logic is a function of its inputs, the clock included; each companion test feeds it a
deliberately wrong input. The scan runs over repositories made in a temporary directory.
"""

import json
import re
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


BY_HAND = """\
# The inventory. Sections hold indented lists.
secrets:
  - what: a first credential
    why: it must exist before the code
    status: current
    next_check: "2027-03-09"
    exit: "none: a credential must exist"
hosting:
  - what: a shared host
    status: leaving
    next_check: "2026-12-03"
    exit: "when: it expires"
not_adopted:
  - what: a nightly copy
    why: evaluated and left out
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
    if "actions/create-github-app-token@" not in text:
        faults.append("the pull request is not opened with the token of an App")
    if "git push" in text or "git commit" in text:
        faults.append("a commit made on the runner is not signed: use the action")
    if "gh api" in text:
        faults.append("the platform's API is called by hand")
    if text.count("peter-evans/create-pull-request@") != 1:
        faults.append("not exactly one place that opens a pull request")
    elif not re.search(r"create-pull-request@[0-9a-f]{40} # v\d", text):
        faults.append("the action is not pinned by its commit with the version")
    if "sign-commits: true" not in text:
        faults.append("the commit is not signed")
    if "gh pr create" in text or "gh pr edit" in text or "gh issue" in text:
        faults.append("a pull request is made outside the action")
    if "add-paths: work" not in text:
        faults.append("the files committed are not limited to work/")
    if "gh pr list --state open" not in text or "due/scan-" not in text:
        faults.append("an open pull request of the scan is not looked for")
    if "gh pr comment" in text:
        faults.append("it makes noise outside the one pull request")
    return faults


def test_due_scan_workflow_opens_one_pull_request_only_when_records_are_written():
    assert workflow_faults(WORKFLOW.read_text()) == []


def test_due_scan_workflow_opens_one_pull_request_only_when_records_are_written_detects_violation():
    good = WORKFLOW.read_text()
    assert workflow_faults(good) == []
    assert workflow_faults(good.replace("actions/create-github-app-token@", "x/y@"))
    assert workflow_faults(good + "\n gh api repos/x/git/refs\n")
    assert workflow_faults(good.replace("sign-commits: true", "sign-commits: false"))
    assert workflow_faults(good + "\n gh pr create\n")
    assert workflow_faults(good.replace("due/scan-", "x/"))
    assert workflow_faults(good.replace("add-paths: work", "add-paths: ."))
    assert workflow_faults(re.sub(r"(create-pull-request@)[0-9a-f]{40}", r"\1v8", good))


# ---- the deadlines of the register are watched every day ----------------------------------


def run_scan(root, *args):
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/due/due_scan.py"),
            "--root",
            str(root),
            *args,
        ],
        check=False,
        capture_output=True,
        text=True,
    )


def test_due_scan_reminds_again_at_seven_days(tmp_path):
    root = make_repo(tmp_path, {"deadlines.yaml": DEADLINES})
    assert len(write_scan(root, date(2026, 12, 3))) == 1, "the first, 23 days before"
    assert write_scan(root, date(2026, 12, 18)) == [], "8 days before: not yet"
    again = write_scan(root, date(2026, 12, 19))
    assert len(again) == 1, "7 days before, the first is still open"
    fields = wt.parse(again[0][1])[0]
    assert fields["source"].endswith(":2026-12-26:7d")
    assert fields["priority"] == "high"
    assert write_scan(root, date(2026, 12, 20)) == [], "once only"


def test_due_scan_reminds_again_at_seven_days_detects_violation(tmp_path):
    root = make_repo(tmp_path, {"deadlines.yaml": DEADLINES})
    first = write_scan(root, date(2026, 12, 3))
    path = root / "work" / f"{first[0][0]}.md"
    path.write_text(path.read_text().replace("state: open", "state: done"))
    assert write_scan(root, date(2026, 12, 20)) == [], (
        "a closed record needs no reminder"
    )
    (tmp_path / "b").mkdir()
    other = make_repo(tmp_path / "b", {"deadlines.yaml": DEADLINES})
    assert len(write_scan(other, date(2026, 12, 20))) == 1, (
        "first seen late: one record"
    )


def test_due_scan_files_a_past_deadline_as_a_problem_report(tmp_path):
    root = make_repo(tmp_path, {"deadlines.yaml": DEADLINES})
    made = write_scan(root, date(2026, 12, 28))
    fields = wt.parse(made[0][1])[0]
    assert fields["type"] == "problem-report"
    assert fields["priority"] == "high"


def test_due_scan_files_a_past_deadline_as_a_problem_report_detects_violation(tmp_path):
    root = make_repo(tmp_path, {"deadlines.yaml": DEADLINES})
    made = write_scan(root, date(2026, 12, 20))
    assert wt.parse(made[0][1])[0]["type"] == "work-item", "a future date is no report"


def test_due_scan_refuses_a_register_it_cannot_read(tmp_path):
    cases = {
        "malformed-date": DEADLINES.replace("2026-12-26", "26/12/2026"),
        "impossible-date": DEADLINES.replace("2026-12-26", "2026-02-31"),
        "no-date": DEADLINES.replace("  expires: 2026-12-26\n", ""),
        "empty-file": "# nothing\n",
    }
    for name, text in cases.items():
        (tmp_path / name).mkdir()
        root = make_repo(tmp_path / name, {"deadlines.yaml": text})
        result = run_scan(root, "--today", "2026-12-03")
        assert result.returncode == 1, name
        assert "deadlines.yaml" in result.stderr, name
        assert list((root / "work").iterdir()) == [], f"{name}: nothing is written"


def test_due_scan_refuses_a_register_it_cannot_read_detects_violation(tmp_path):
    (tmp_path / "a").mkdir()
    (tmp_path / "b").mkdir()
    root = make_repo(tmp_path / "a", {"deadlines.yaml": DEADLINES})
    result = run_scan(root, "--today", "2026-12-03")
    assert result.returncode == 0
    assert result.stderr == ""
    bare = make_repo(tmp_path / "b", {})
    assert run_scan(bare, "--today", "2026-12-03").returncode == 0, (
        "no register, no error"
    )


def test_due_scan_reads_the_register_of_the_platform_folder():
    config = ds.load_config(ROOT.parent, "due.toml")
    register = ROOT.parent / config["deadlines"]["file"]
    assert register.is_file()
    assert ds.register_faults(ROOT.parent, config) == []
    assert ds.deadlines_due(register.read_text(), "x"), "the register holds deadlines"


def test_due_scan_reads_the_register_of_the_platform_folder_detects_violation(tmp_path):
    config = {"deadlines": {"file": "infrastructure/deadlines.yaml"}}
    assert ds.register_faults(tmp_path, config) == [], "an absent file is skipped"
    (tmp_path / "infrastructure").mkdir()
    (tmp_path / "infrastructure/deadlines.yaml").write_text("")
    assert ds.register_faults(tmp_path, config)


def workflow_schedule_faults(text):
    faults = []
    if not re.search(r'(?m)^  schedule:\n    - cron: "\d+ \d+ \* \* \*"$', text):
        faults.append("no daily schedule")
    if "workflow_dispatch:" not in text:
        faults.append("it cannot be started by hand")
    if not re.search(r"(?m)^defaults:\n  run:\n    shell: bash$", text):
        faults.append("the shell is not bash")
    if re.search(r"(?m)^#.*\bDISABLED\b", "\n".join(text.splitlines()[:30])):
        faults.append("it is still marked disabled")
    return faults


def test_due_scan_workflow_runs_every_day():
    assert workflow_schedule_faults(WORKFLOW.read_text()) == []


def test_due_scan_workflow_runs_every_day_detects_violation():
    good = WORKFLOW.read_text()
    assert workflow_schedule_faults(
        good.replace('- cron: "41 5 * * *"', "- cron: weekly")
    )
    assert workflow_schedule_faults(good.replace("  schedule:", "  push:"))
    assert workflow_schedule_faults(good.replace("shell: bash", "shell: sh"))
    assert workflow_schedule_faults("# DISABLED in the import\n" + good)


# ---- aHandMadeConfigurationIsRecheckedByItsNextCheckDate ------------------------


def test_due_scan_rechecks_a_hand_made_configuration_on_its_next_check(tmp_path):
    root = make_repo(tmp_path, {"infrastructure/configured-by-hand.yaml": BY_HAND})
    config = {"configured-by-hand": {"file": "infrastructure/configured-by-hand.yaml"}}
    made = ds.scan(root, config, TODAY)
    assert sources_of(made) == ["by-hand:a-shared-host:2026-12-03"], "today, not 2027"
    fields, body = wt.parse(made[0][1])
    assert "Check a shared host: still by hand? exit still valid?" in body
    assert fields["type"] == "work-item", "due today is not yet overdue"
    for stem, text in made:
        (root / "work" / f"{stem}.md").write_text(text)
    assert ds.scan(root, config, TODAY) == [], "filed once"
    later = ds.scan(root, config, date(2027, 3, 9))
    assert "by-hand:a-first-credential:2027-03-09" in sources_of(later)
    by_hand = [t for _, t in later if "by-hand:" in wt.parse(t)[0]["source"]]
    assert wt.parse(by_hand[0])[0]["type"] == "work-item"
    past = ds.scan(root, config, date(2027, 3, 12))
    by_hand = [t for _, t in past if "by-hand:" in wt.parse(t)[0]["source"]]
    assert wt.parse(by_hand[0])[0]["type"] == "problem-report", "a past date"


def test_due_scan_rechecks_a_hand_made_configuration_on_its_next_check_detects_violation(
    tmp_path,
):
    root = make_repo(tmp_path, {"infrastructure/configured-by-hand.yaml": BY_HAND})
    config = {"configured-by-hand": {"file": "infrastructure/configured-by-hand.yaml"}}
    assert ds.scan(root, config, date(2026, 12, 2)) == [], "a date to come opens nothing"
    off = {"configured-by-hand": {**config["configured-by-hand"], "enabled": False}}
    assert ds.scan(root, off, TODAY) == [], "a source switched off is not read"


def test_due_scan_reads_the_inventory_of_the_platform_folder():
    config = ds.load_config(ROOT.parent, "due.toml")
    register = ROOT.parent / config["configured-by-hand"]["file"]
    assert register.is_file()
    assert ds.register_faults(ROOT.parent, config) == []
    entries = ds.by_hand_due(register.read_text(), "x")
    assert len(entries) == len(
        [e for e in ds.yaml_list(register.read_text()) if "next_check" in e]
    ), "every entry that has a next_check is read"
    assert entries


def test_due_scan_reads_the_inventory_of_the_platform_folder_detects_violation(
    tmp_path,
):
    config = {"configured-by-hand": {"file": "infrastructure/configured-by-hand.yaml"}}
    assert ds.register_faults(tmp_path, config) == [], "an absent file is skipped"
    (tmp_path / "infrastructure").mkdir()
    path = tmp_path / "infrastructure/configured-by-hand.yaml"
    path.write_text("secrets:\n  - what: x\n    next_check: soon\n")
    assert ds.register_faults(tmp_path, config), "no valid date watches nothing"
    path.write_text("")
    assert ds.register_faults(tmp_path, config)


# ---- everyDeadlineOfASchemaIsReadByAnAdapterOfTheDueScan -------------------------


def schemas_of_the_folder():
    folder = ROOT / "schemas"
    return {
        path.name: json.loads(path.read_text())
        for path in sorted(folder.glob("*.schema.json"))
    }


def test_every_deadline_of_a_schema_is_read_by_an_adapter_of_the_due_scan():
    schemas = schemas_of_the_folder()
    assert ds.dated_fields(schemas["configured-by-hand.schema.json"]) == {"next_check"}
    assert ds.dated_fields(schemas["deadlines.schema.json"]) == {"expires"}
    assert ds.unwatched_deadlines(schemas) == []
    for name in ("configured-by-hand.schema.json", "deadlines.schema.json"):
        text = json.dumps(schemas[name])
        assert ds.DEADLINE_REF in text, f"{name} uses the shared deadline definition"


def test_every_deadline_of_a_schema_is_read_by_an_adapter_of_the_due_scan_detects_violation():
    ref = {"$ref": ds.DEADLINE_REF}
    schemas = {
        "new.schema.json": {"type": "array", "items": {"properties": {"review_by": ref}}},
        "named.schema.json": {"properties": {"next_check": {"type": "string"}}},
        "text.schema.json": {"properties": {"renew": {"type": "string"}}},
    }
    assert ds.unwatched_deadlines(schemas) == [
        ("named.schema.json", "next_check"),
        ("new.schema.json", "review_by"),
    ], "a field that uses the definition or is named like a date, with no adapter"
    adapters = {"x": (lambda *_: [], (("new.schema.json", "review_by"),))}
    assert ds.unwatched_deadlines({"new.schema.json": schemas["new.schema.json"]}, adapters) == []
    real = schemas_of_the_folder()
    without = {k: v for k, v in ds.ADAPTERS.items() if k != ds.BY_HAND}
    assert ds.unwatched_deadlines(real, without) == [
        ("configured-by-hand.schema.json", "next_check")
    ], "an adapter taken away leaves its schema field unwatched"
