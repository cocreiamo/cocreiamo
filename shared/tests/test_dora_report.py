"""The four DORA measures from the run data of GitHub (mise-tasks/metrics/dora_report.py).

Each test feeds the pure functions runs and pull requests, with a deliberately wrong one
that must not be counted.
"""

from datetime import date

import dora_report as dr

SINCE, UNTIL = date(2026, 11, 27), date(2026, 12, 9)


def run(workflow, conclusion, start, end=None):
    return {
        "workflow": workflow,
        "conclusion": conclusion,
        "started": start,
        "finished": end or start,
    }


def test_deployment_frequency_counts_successful_runs_per_week():
    runs = [
        run("apply.yml", "success", "2026-11-30T10:00:00Z"),
        run("deploy-sites.yml", "success", "2026-12-01T10:00:00Z"),
        run("apply.yml", "cancelled", "2026-12-02T10:00:00Z"),
        run("apply.yml", "success", "2026-12-08T10:00:00Z"),
    ]
    table = dr.weekly(runs, [], SINCE, UNTIL)
    assert table["2026-W49"]["deployment_frequency"] == 2
    assert table["2026-W50"]["deployment_frequency"] == 1
    assert table["2026-W48"]["deployment_frequency"] == 0


def test_change_failure_rate_is_failed_over_completed_deployments():
    runs = [
        run("apply.yml", "failure", "2026-12-01T10:00:00Z"),
        run("apply.yml", "success", "2026-12-01T12:00:00Z"),
        run("apply.yml", "skipped", "2026-12-01T13:00:00Z"),
    ]
    table = dr.weekly(runs, [], SINCE, UNTIL)
    assert table["2026-W49"]["change_failure_rate"] == 0.5
    assert table["2026-W48"]["change_failure_rate"] is None


def test_time_to_restore_is_to_the_next_success_of_the_same_workflow():
    runs = [
        run("apply.yml", "failure", "2026-12-01T10:00:00Z"),
        run("deploy-sites.yml", "success", "2026-12-01T10:30:00Z"),
        run("apply.yml", "success", "2026-12-01T12:00:00Z", "2026-12-01T12:10:00Z"),
    ]
    table = dr.weekly(runs, [], SINCE, UNTIL)
    assert table["2026-W49"]["time_to_restore_minutes"] == 130
    assert table["2026-W49"]["open_failures"] == 0


def test_time_to_restore_is_to_the_next_success_of_the_same_workflow_detects_violation():
    runs = [
        run("apply.yml", "failure", "2026-12-01T10:00:00Z"),
        run("deploy-sites.yml", "success", "2026-12-01T11:00:00Z"),
    ]
    row = dr.weekly(runs, [], SINCE, UNTIL)["2026-W49"]
    assert row["time_to_restore_minutes"] is None
    assert row["open_failures"] == 1


def test_change_lead_time_is_first_commit_to_merge():
    pulls = [
        {"merged": "2026-12-01T12:00:00Z", "first_commit": "2026-12-01T10:00:00Z"},
        {"merged": "2026-12-02T12:00:00Z", "first_commit": "2026-12-02T10:00:00Z"},
        {"merged": "2026-12-02T12:00:00Z", "first_commit": None},
    ]
    table = dr.weekly([], pulls, SINCE, UNTIL)
    assert table["2026-W49"]["change_lead_time_minutes"] == 120


def test_deployment_frequency_counts_successful_runs_per_week_detects_violation():
    runs = [run("apply.yml", "success", "2026-11-20T10:00:00Z")]
    table = dr.weekly(runs, [], SINCE, UNTIL)
    assert all(row["deployment_frequency"] == 0 for row in table.values())


def test_change_failure_rate_is_failed_over_completed_deployments_detects_violation():
    table = dr.weekly([], [], SINCE, UNTIL)
    text = dr.render(table, SINCE, UNTIL, None, None)
    assert "| 2026-W48 | 0 |  |  |  | 0 |" in text
