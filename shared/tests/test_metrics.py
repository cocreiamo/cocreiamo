"""The measures of the way of working (mise-tasks/metrics/metrics_report.py).

Each measure is a function of its inputs; each companion test feeds it a deliberately
wrong input that it must not count. The task runs against a repository made in a
temporary directory.
"""

import json
import subprocess
import sys

import metrics_report as mr
import pytest
from sysml_model import ROOT

BLOCK = """```lot-close
tokens_author: 100
seconds_author: 60
tool_uses_author: 3
tokens_judge: 50
seconds_judge: 30
tool_uses_judge: 1
tokens_fixer: 0
seconds_fixer: 0
tool_uses_fixer: 0
verification_rounds: 1
rework_rounds: 0
findings_blocking: 0
findings_question: 0
findings_note: 0
findings_confirmed: 0
```"""
VERDICT_REJECTED = "- 2026-12-03T10:00Z verdict rejected by judge / run-1 (sonnet)"
VERDICT_ACCEPTED = "- 2026-12-03T11:00Z verdict accepted by judge / run-2 (sonnet)"


def record(state, type_="work-item", links="[]", log="", extra=""):
    return f"""---
type: {type_}
state: {state}
owner: platform
author: platform / instance-1 (sonnet) from .github
created: "2026-12-03"
links: {links}
---

# A record

## Description

Text.
{extra}
## Log

- 2026-12-03T00:00Z opened
{log}
"""


def git(root, *args):
    subprocess.run(
        ["git", "-C", str(root), "-c", "commit.gpgsign=false", *args],
        check=True,
        capture_output=True,
        text=True,
        env={
            "GIT_AUTHOR_NAME": "t",
            "GIT_AUTHOR_EMAIL": "t@example.org",
            "GIT_COMMITTER_NAME": "t",
            "GIT_COMMITTER_EMAIL": "t@example.org",
            "PATH": "/usr/bin:/bin",
        },
    )


def commit(root, stem, text, when):
    (root / "work").mkdir(exist_ok=True)
    (root / "work" / f"{stem}.md").write_text(text)
    git(root, "add", "-A")
    env_when = f"{when}"
    git(root, "commit", "-q", "-m", stem, "--date", env_when)


# ---- lead time ------------------------------------------------------------------------


def test_change_lead_time_is_from_first_commit_to_done():
    history = [
        ("2026-12-03T10:00:00+00:00", "open"),
        ("2026-12-03T10:20:00+00:00", "in-progress"),
        ("2026-12-03T10:30:00+00:00", "done"),
    ]
    assert mr.lead_minutes(history) == 30
    reopened = [*history, ("2026-12-03T11:00:00+00:00", "open")]
    reopened += [("2026-12-03T12:00:00+00:00", "done")]
    assert mr.lead_minutes(reopened) == 120, "the last time it became done"
    kept = [*history, ("2026-12-03T13:00:00+00:00", "done")]
    assert mr.lead_minutes(kept) == 30, "a commit that keeps done is not a new done"


def test_change_lead_time_is_from_first_commit_to_done_detects_violation():
    assert mr.lead_minutes([]) is None
    assert mr.lead_minutes([("2026-12-03T10:00:00+00:00", "open")]) is None
    not_done = [
        ("2026-12-03T10:00:00+00:00", "done"),
        ("2026-12-03T11:00:00+00:00", "open"),
    ]
    assert mr.lead_minutes(not_done) is None, "a record that is not done now has none"
    assert mr.lead_minutes([("x", "open"), ("y", "done")]) is None, "not a time"
    backwards = [
        ("2026-12-03T10:00:00+00:00", "open"),
        ("2026-12-03T09:00:00+00:00", "done"),
    ]
    assert mr.lead_minutes(backwards) is None


# ---- rework ---------------------------------------------------------------------------


def test_rework_rate_is_done_items_reopened_or_rejudged():
    done_open_done = [("t1", "open"), ("t2", "done"), ("t3", "open"), ("t4", "done")]
    assert mr.reopenings(done_open_done) == 1
    two_verdicts = f"## Log\n{VERDICT_REJECTED}\n{VERDICT_ACCEPTED}\n"
    assert mr.rework(done_open_done, two_verdicts) == 2
    assert mr.rework([("t1", "open")], f"## Log\n{VERDICT_ACCEPTED}\n") == 0


def test_rework_rate_is_done_items_reopened_or_rejudged_detects_violation():
    assert mr.reopenings([("t1", "open"), ("t2", "in-progress"), ("t3", "done")]) == 0
    assert mr.reopenings([("t1", "done"), ("t2", "done")]) == 0
    assert mr.reopenings([("t1", "done"), ("t2", None)]) == 1, "a deletion leaves done"
    assert mr.rework([], "## Log\n") == 0
    assert mr.rework([], "## Log\n- 2026-12-03T10:00Z judged it again\n") == 0


# ---- rejected verdicts ----------------------------------------------------------------


def test_rejected_verdicts_are_counted_from_the_log():
    body = f"## Log\n{VERDICT_REJECTED}\n{VERDICT_ACCEPTED}\n{VERDICT_REJECTED}\n"
    assert mr.rejected(body) == 2
    assert mr.verdicts(body) == ["rejected", "accepted", "rejected"]


def test_rejected_verdicts_are_counted_from_the_log_detects_violation():
    assert mr.rejected("## Log\n- 2026-12-03T10:00Z the verdict was rejected\n") == 0
    assert mr.rejected("## Log\n- 2026-12-03T10:00Z verdict rejected by someone\n") == 0
    assert mr.rejected(f"## Description\n{VERDICT_REJECTED}\n## Log\n") == 0, (
        "outside the Log"
    )
    assert mr.rejected("") == 0


# ---- escaped defects ------------------------------------------------------------------


def test_change_failure_rate_is_done_items_with_a_linked_problem_report():
    records = [
        ("2026-12-03-item", {"type": "work-item", "state": "done"}),
        (
            "2026-12-03-bug",
            {
                "type": "problem-report",
                "state": "open",
                "links": ["../work/2026-12-03-item.md"],
            },
        ),
        (
            "2026-12-03-bug-2",
            {"type": "problem-report", "state": "open", "links": ["2026-12-03-item"]},
        ),
    ]
    assert mr.escaped_defects(records) == {"2026-12-03-item": 2}


def test_change_failure_rate_is_done_items_with_a_linked_problem_report_detects_violation():
    open_item = ("2026-12-03-item", {"type": "work-item", "state": "open"})
    bug = (
        "2026-12-03-bug",
        {"type": "problem-report", "links": ["2026-12-03-item.md"]},
    )
    assert mr.escaped_defects([open_item, bug]) == {}, "the item is not done"
    done = ("2026-12-03-item", {"type": "work-item", "state": "done"})
    other = (
        "2026-12-03-bug",
        {"type": "problem-report", "links": ["2026-12-03-item-2.md"]},
    )
    assert mr.escaped_defects([done, other]) == {"2026-12-03-item": 0}
    not_a_report = (
        "2026-12-03-bug",
        {"type": "work-item", "links": ["2026-12-03-item.md"]},
    )
    assert mr.escaped_defects([done, not_a_report]) == {"2026-12-03-item": 0}


# ---- cost -----------------------------------------------------------------------------


def test_cost_per_work_item_is_read_from_end_of_task_numbers():
    assert mr.cost(f"## Description\n{BLOCK}\n## Log\n") == {
        "tokens": 150,
        "seconds": 90,
    }


def test_cost_per_work_item_is_read_from_end_of_task_numbers_detects_violation():
    assert mr.cost("## Description\nno numbers\n") is None, "absent, never zero"
    assert mr.cost(BLOCK.replace("tokens_author: 100", "tokens_author: many")) is None
    assert mr.cost(BLOCK.replace("tokens_judge: 50\n", "")) is None, "a key is missing"


# ---- the task -------------------------------------------------------------------------


@pytest.fixture
def repository(tmp_path):
    git(tmp_path, "init", "-q", "-b", "main")
    item = "2026-12-03-the-item"
    commit(tmp_path, item, record("open"), "2026-12-03T10:00:00+00:00")
    commit(
        tmp_path,
        item,
        record("done", log=f"{VERDICT_REJECTED}\n{VERDICT_ACCEPTED}", extra=BLOCK),
        "2026-12-03T10:30:00+00:00",
    )
    commit(
        tmp_path,
        "2026-12-03-the-bug",
        record("open", type_="problem-report", links=f"[{item}.md]").replace(
            "## Log", "## Evidence\n\nA trace.\n\n## Log"
        ),
        "2026-12-03T12:00:00+00:00",
    )
    return tmp_path


def run_task(root, *arguments):
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/metrics/metrics_report.py"),
            "--root",
            str(root),
            *arguments,
        ],
        check=False,
        capture_output=True,
        text=True,
    )


def test_metrics_are_generated_from_records_and_history(repository):
    result = run_task(repository, "--json")
    assert result.returncode == 0, result.stderr
    report = json.loads(result.stdout)
    [row] = report["records"]
    assert row["lead_minutes"] == 30
    assert row["rework"] == 1
    assert row["rejected_verdicts"] == 1
    assert row["escaped_defects"] == 1
    assert row["cost"] == {"tokens": 150, "seconds": 90}
    summary = report["summary"]
    assert summary["median_change_lead_minutes"] == 30
    assert summary["change_failure_rate"] == 1.0
    assert summary["rework_rate"] == 1.0
    assert summary["rejected_verdict_rate"] == 0.5
    assert summary["deployments"] == 3
    assert summary["deployments_per_week"] == 3.0
    assert "the-item" in run_task(repository).stdout
    assert not [p for p in repository.iterdir() if p.name not in ("work", ".git")], (
        "the task writes no file"
    )
    assert run_task(ROOT.parent).returncode == 0, "it runs on the monorepo"


def test_metrics_are_generated_from_records_and_history_detects_violation(
    repository, tmp_path_factory
):
    empty = tmp_path_factory.mktemp("empty")
    assert run_task(empty).returncode != 0, "no work/ is no measure, never an empty one"
    assert run_task(repository, "--since", "not-a-date").returncode != 0
    after = run_task(repository, "--since", "2026-12-04", "--json")
    assert json.loads(after.stdout)["records"] == [], "outside the period"


# ---- deployment frequency -------------------------------------------------------------


def test_deployment_frequency_is_merges_to_the_main_line_per_week():
    times = [f"2026-12-0{d}T10:00:00+00:00" for d in (1, 2, 3, 4)]
    assert mr.per_week(times) == 4.0, "less than a week counts as one week"
    two_weeks = [*times, "2026-12-14T10:00:00+00:00"]
    assert mr.per_week(two_weeks) == 2.5, "five deployments over fourteen days"
    assert mr.per_week(times, mr.date(2026, 12, 1), mr.date(2026, 12, 14)) == 2.0


def test_deployment_frequency_is_merges_to_the_main_line_per_week_detects_violation():
    assert mr.per_week([]) is None
    assert mr.per_week(["not a time"]) is None


# ---- failed deployment recovery time --------------------------------------------------


def test_failed_deployment_recovery_time_is_problem_report_opened_to_done(repository):
    done = [
        ("2026-12-03T12:00:00+00:00", "open"),
        ("2026-12-03T14:30:00+00:00", "done"),
    ]
    assert mr.lead_minutes(done) == 150
    fixed = record("done", type_="problem-report").replace(
        "## Log", "## Evidence\n\nA trace.\n\n## Log"
    )
    commit(repository, "2026-12-03-the-bug", fixed, "2026-12-03T14:00:00+00:00")
    reports = json.loads(run_task(repository, "--json").stdout)["problem_reports"]
    assert reports == [
        {"record": "2026-12-03-the-bug", "recovery_minutes": 120, "cost": None}
    ]


def test_failed_deployment_recovery_time_is_problem_report_opened_to_done_detects_violation(
    repository,
):
    result = json.loads(run_task(repository, "--json").stdout)
    assert result["problem_reports"] == [
        {"record": "2026-12-03-the-bug", "recovery_minutes": None, "cost": None}
    ], "a report that is not done has no recovery time"
    assert result["summary"]["median_failed_deployment_recovery_minutes"] is None


# ---- the series -----------------------------------------------------------------------

MONDAY = mr.date(2026, 12, 7)


def test_metrics_series_holds_one_line_per_week_per_measure(repository):
    week, monday, sunday = mr.last_complete_week(MONDAY)
    assert (week, monday.isoformat(), sunday.isoformat()) == (
        "2026-W49",
        "2026-11-30",
        "2026-12-06",
    )
    totals = {key: 1 for _, key in mr.SERIES_MEASURES} | {"change_failure_rate": None}
    lines = mr.series_lines("", week, totals)
    assert lines[0] == mr.SERIES_HEADER
    assert len(lines) == 1 + len(mr.SERIES_MEASURES)
    assert "2026-W49,deployment_frequency,1,,1" in lines
    assert "2026-W49,change_failure_rate,,,1" in lines, "no value is an empty value"
    written = mr.append_series(repository, "metrics/series.csv", MONDAY)
    assert written[0] == mr.SERIES_HEADER
    assert mr.append_series(repository, "metrics/series.csv", MONDAY) == []
    text = (repository / "metrics" / "series.csv").read_text()
    assert text.count("deployment_frequency") == 1
    assert run_task_series(repository, "--today", "2026-12-14").returncode == 0
    assert "2026-W50,rework_rate" in (repository / "metrics" / "series.csv").read_text()


def run_task_series(root, *arguments):
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/metrics/metrics_report.py"),
            "--series",
            "metrics/series.csv",
            "--root",
            str(root),
            *arguments,
        ],
        check=False,
        capture_output=True,
        text=True,
    )


def test_metrics_series_holds_one_line_per_week_per_measure_detects_violation():
    held = "2026-W49,rework_rate,0.5,,1\n"
    totals = {key: 1 for _, key in mr.SERIES_MEASURES}
    lines = mr.series_lines(held, "2026-W49", totals)
    assert "2026-W49,rework_rate,1,,1" not in lines, (
        "a week and measure held are not written again"
    )
    assert mr.SERIES_HEADER not in lines, "the header is written once"


SECURITY = '{"critical": 0, "high": 2, "medium": 5, "low": 1, "median_days_to_patch": 6.5, "libyear": 3.25}'


def test_metrics_series_holds_one_line_per_week_per_measure_security_measures(
    repository,
):
    written = mr.append_series(repository, "metrics/series.csv", MONDAY, SECURITY)
    assert "2026-W49,open_vulnerabilities_high,2,,1" in written
    assert "2026-W49,open_vulnerabilities_critical,0,,1" in written, "zero is a value"
    assert "2026-W49,median_days_to_patch,6.5,,1" in written
    assert "2026-W49,libyear,3.25,,1" in written
    assert mr.append_series(repository, "metrics/series.csv", MONDAY, SECURITY) == []
    gaps = mr.security_totals('{"high": 1}')
    assert gaps["libyear"] is None
    lines = mr.series_lines("", "2026-W49", gaps, mr.SECURITY_MEASURES)
    assert "2026-W49,libyear,,,1" in lines, (
        "a value that was not given is empty, never zero"
    )
    without = mr.append_series(repository, "metrics/other.csv", MONDAY)
    assert not any("libyear" in line for line in without)


def test_metrics_series_holds_one_line_per_week_per_measure_security_measures_detects_violation(
    repository,
):
    for text in ("[]", '{"high": -1}', '{"libyear": "3"}', '{"low": true}', "{"):
        try:
            mr.security_totals(text)
        except TypeError, ValueError:
            continue
        raise AssertionError(f"{text} was accepted")
    (repository / "bad.json").write_text('{"high": -1}')
    ran = run_task_series(repository, "--security", str(repository / "bad.json"))
    assert ran.returncode == 1 and "non-negative" in ran.stderr


def test_metrics_series_is_append_only(repository):
    mr.append_series(repository, "metrics/series.csv", MONDAY)
    git(repository, "add", "-A")
    git(repository, "commit", "-q", "-m", "series")
    mr.append_series(repository, "metrics/series.csv", mr.date(2026, 12, 14))
    git(repository, "add", "-A")
    git(repository, "commit", "-q", "-m", "series 2")
    assert mr.series_faults(repository, "metrics/series.csv") == []
    assert mr.series_faults(repository, "metrics/absent.csv") == [], "no file, no fault"
    checked = subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/metrics/metrics_report.py"),
            "--check-series",
            "metrics/series.csv",
            "--root",
            str(repository),
        ],
        check=False,
        capture_output=True,
        text=True,
    )
    assert checked.returncode == 0, checked.stderr
    assert (
        subprocess.run(
            [
                sys.executable,
                "-I",
                str(ROOT / "mise-tasks/metrics/metrics_report.py"),
                "--check-series",
                "metrics/series.csv",
            ],
            cwd=ROOT,
            check=False,
        ).returncode
        == 0
    ), "this repository's own series, if any"


def test_metrics_series_is_append_only_detects_violation(repository):
    mr.append_series(repository, "metrics/series.csv", MONDAY)
    git(repository, "add", "-A")
    git(repository, "commit", "-q", "-m", "series")
    path = repository / "metrics" / "series.csv"
    path.write_text(
        path.read_text().replace("deployment_frequency,3", "deployment_frequency,9", 1)
    )
    git(repository, "add", "-A")
    git(repository, "commit", "-q", "-m", "a past value changed")
    assert mr.series_faults(repository, "metrics/series.csv"), (
        "a changed line is a fault"
    )
    checked = subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/metrics/metrics_report.py"),
            "--check-series",
            "metrics/series.csv",
            "--root",
            str(repository),
        ],
        check=False,
        capture_output=True,
        text=True,
    )
    assert checked.returncode != 0
    assert mr.deletions("@abc\n0\t0\tx\n") == []
    assert mr.deletions("@abc\n2\t1\tmetrics/series.csv\n") == [("abc", "1")]
