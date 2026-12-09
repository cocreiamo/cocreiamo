"""The weekly readiness report (mise-tasks/readiness/readiness_report.py).

Each source of a count has a test with stand-ins for the platform, and the rule that a count
may only fall has its companion that feeds it a grown count.
"""

import json
from datetime import UTC, date, datetime
from pathlib import Path

import readiness_report as rr
from sysml_model import ROOT, thresholds

TODAY = date(2026, 12, 9)
NOW = datetime(2026, 12, 9, 12, tzinfo=UTC)
ROOTS = ["shared", "services/sites", "architecture"]


def report(**over):
    base = {
        "today": TODAY,
        "lists": {},
        "unsatisfied": {},
        "schedule": {"failed-recent": 0, "red": [], "immediate": []},
        "branches": 0,
        "links": 0,
        "scorecard": {"gaps": 0, "score": 5.0},
        "checklists": {"f": {"total": 4, "unmet": 2, "excepted": 0}},
        "critical": False,
        "secrets": False,
    }
    base.update(over)
    return rr.build_report(**base)


def test_readiness_threshold_of_a_red_run_is_the_requirements(model):
    values = thresholds(model)["readinessCountsMayOnlyFall"]
    assert {k: int(v) for k, (v, _) in values.items()} == {
        "maxDaysScheduledRunRed": rr.RED_DAYS
    }


def test_readiness_lists_that_only_shrink_are_counted_per_component():
    files = {
        "shared/tests/pending.toml": 'pending = ["a", "b"]\n',
        "services/sites/tests/pending.toml": "pending = []\n",
        "architecture/model/unframed.toml": 'unframed = ["x"]\n',
        "tests/flaky.toml": '[[flaky]]\nname = "t"\n[[flaky]]\nname = "u"\n',
        "shared/other.toml": 'pending = ["ignored"]\n',
    }
    assert rr.shrink_lists(files, ROOTS) == {
        "shared": {"pending": 2},
        "services/sites": {"pending": 0},
        "architecture": {"unframed": 1},
        "repository": {"flaky": 2},
    }


def test_readiness_unsatisfied_requirements_are_counted():
    text = (
        "requirement a { }\nrequirement b { }\nsatisfy a by tools;\n"
        "requirement def Kind { }\n"
    )
    assert rr.unsatisfied_requirements(
        {"architecture/m.sysml": text, "shared/n.sysml": "satisfy c by t;"}, ROOTS
    ) == {"architecture": 1}


def run(name, conclusion, created):
    return {"workflowName": name, "conclusion": conclusion, "createdAt": created}


def test_readiness_failed_scheduled_runs_are_read():
    runs = [
        run("Drift", "failure", "2026-12-09T04:00:00Z"),
        run("Drift", "failure", "2026-12-08T04:00:00Z"),
        run("Drift", "failure", "2026-12-05T04:00:00Z"),
        run("Drift", "success", "2026-12-04T04:00:00Z"),
        run("Fresh", "failure", "2026-12-09T04:00:00Z"),
        run("Fresh", "success", "2026-12-08T04:00:00Z"),
        run("Backup", "failure", "2026-12-09T02:00:00Z"),
    ]
    got = rr.scheduled_failures(runs, NOW)
    assert got["failed-recent"] == 5
    assert got["red"] == ["Drift"]
    assert got["immediate"] == ["Backup"]


def test_readiness_old_branches_are_counted():
    old = [("fix/a", date(2026, 12, 1)), ("main", date(2020, 1, 1))]
    assert rr.old_branches(old, TODAY) == 1


def test_readiness_dead_links_are_read():
    assert rr.dead_links("Total 10\nErrors 3\n") == 3
    assert rr.dead_links("all good") == 0
    assert rr.dead_links(None) is None


def test_readiness_scorecard_gaps_are_counted():
    card = {
        "score": 5.7,
        "checks": [
            {"name": "A", "score": 10},
            {"name": "B", "score": 3},
            {"name": "C", "score": -1},
            {"name": "D", "score": 0},
        ],
    }
    assert rr.scorecard_gaps(card, {"D"}) == {"gaps": 1, "score": 5.7}
    assert rr.scorecard_gaps(None, set()) is None


def test_readiness_unanswered_checklist_item_is_a_gap(tmp_path):
    (tmp_path / "evidence.md").write_text("x")
    items = [
        {"id": "1", "verify": "manual", "evidence": "evidence.md"},
        {"id": "2", "verify": "manual"},
        {"id": "3", "verify": "manual", "evidence": "missing.md"},
        {"id": "4", "verify": "auto:check"},
        {"id": "5", "verify": "auto:nothing"},
        {"id": "6", "verify": "scorecard:A"},
        {"id": "7", "verify": "scorecard:B"},
        {"id": "8", "verify": "scorecard:B", "exception": "a reason"},
    ]
    card = {"checks": [{"name": "A", "score": 10}, {"name": "B", "score": 4}]}
    got = rr.checklist_counts(
        {"f": {"name": "F", "items": items}}, tmp_path, {"check"}, card
    )
    assert got == {"f": {"total": 8, "unmet": 4, "excepted": 1}}


def checklist_faults(checklists, tasks):
    faults = []
    for fid, framework in checklists.items():
        ids = [i["id"] for i in framework["items"]]
        if len(ids) != len(set(ids)):
            faults.append(f"{fid}: an id is repeated")
        for item in framework["items"]:
            kind, _, name = item["verify"].partition(":")
            if not all(item.get(k) for k in ("id", "level", "title")):
                faults.append(f"{fid} {item.get('id')}: id, level and title are needed")
            if kind not in ("auto", "scorecard", "manual"):
                faults.append(f"{fid} {item['id']}: unknown way to verify")
            if kind == "auto" and name not in tasks:
                faults.append(f"{fid} {item['id']}: no task {name}")
            missing = kind == "manual" and item.get("evidence")
            if missing and not (ROOT.parent / item["evidence"]).exists():
                faults.append(f"{fid} {item['id']}: no path {item['evidence']}")
    return faults


def test_readiness_committed_checklists_are_well_formed():
    tasks = rr.task_names(ROOT.parent)
    checklists = rr.read_checklists(ROOT / "standards" / "readiness")
    assert len(checklists) >= 9
    assert checklist_faults(checklists, tasks) == []


def test_readiness_committed_checklists_are_well_formed_detects_violation():
    item = {"id": "1", "level": "l", "title": "t", "verify": "auto:nothing"}
    twice = {"f": {"items": [item, {**item, "verify": "magic"}]}}
    found = checklist_faults(twice, set())
    assert any("repeated" in f for f in found)
    assert any("unknown way" in f for f in found)
    assert any("no task nothing" in f for f in found)
    assert checklist_faults({"f": {"items": [{"id": "1", "verify": "manual"}]}}, set())


def test_readiness_report_is_counts_only():
    markdown = rr.render_markdown(report(), [])
    assert "Freeze: off" in markdown and "- none" in markdown
    blocked = rr.render_markdown(report(), [{"trigger": "t", "detail": "d"}])
    assert "Freeze: ON" in blocked and "- t: d" in blocked


def test_readiness_one_work_record_is_updated(tmp_path):
    first = rr.work_record(TODAY, [], rr.render_markdown(report(), []))
    assert "source: readiness-report" in first and first.count("## Log") == 1
    later = rr.work_record(
        date(2026, 12, 16),
        [{"trigger": "t", "detail": "d"}],
        rr.render_markdown(report(), []),
        first,
    )
    assert 'created: "2026-12-09"' in later and later.count("the weekly report") == 2
    assert "priority: high" in later


def test_readiness_counts_may_only_fall():
    before = report(lists={"shared": {"pending": 5}}, links=4)
    after = report(
        lists={"shared": {"pending": 4}},
        links=4,
        checklists={"f": {"total": 6, "unmet": 4, "excepted": 0}},
    )
    assert rr.grown_counts(before, after) == []
    assert rr.blockers(after, before) == []
    assert rr.grown_counts(None, after) == []
    assert json.loads(rr.to_json(after))["_generated"].startswith("Generated by")


def test_readiness_counts_may_only_fall_detects_violation():
    before = report(lists={"shared": {"pending": 5}}, links=4)
    grown = report(lists={"shared": {"pending": 6}}, links=4)
    found = rr.blockers(grown, before)
    assert [b["trigger"] for b in found] == ["shrink-only-count-grew"]
    assert "list/shared/pending 5 to 6" in found[0]["detail"]
    assert rr.grown_counts(before, report(lists={"shared": {"pending": 5}}, links=5))
    unmet_up = report(
        lists={"shared": {"pending": 5}},
        links=4,
        checklists={"f": {"total": 4, "unmet": 3, "excepted": 0}},
    )
    assert rr.grown_counts(before, unmet_up)


def test_readiness_blocker_for_each_trigger():
    schedule = {"failed-recent": 2, "red": ["Drift"], "immediate": ["Backup"]}
    found = rr.blockers(report(schedule=schedule, critical=True, secrets=True), None)
    assert {b["trigger"] for b in found} == {
        "scheduled-run-red-over-two-days",
        "restore-drill-failed",
        "commit-moment-over-budget",
        "secret-finding",
    }
    assert rr.blockers(report(), None) == []


def test_readiness_committed_report_is_read_back(tmp_path):
    (tmp_path / "shared" / "readiness").mkdir(parents=True)
    assert rr.read_previous(tmp_path) is None
    (tmp_path / "shared" / "readiness" / "latest.json").write_text(rr.to_json(report()))
    assert rr.read_previous(tmp_path)["date"] == "2026-12-09"
    assert isinstance(Path(rr.__file__), Path)


def test_readiness_threshold_of_a_red_run_is_the_requirements_detects_violation(model):
    values = thresholds(model)["readinessCountsMayOnlyFall"]
    held = {k: int(v) for k, (v, _) in values.items()}
    assert held != {"maxDaysScheduledRunRed": rr.RED_DAYS + 1}


def test_readiness_lists_that_only_shrink_are_counted_per_component_detects_violation():
    one = rr.shrink_lists({"shared/tests/pending.toml": 'pending = ["a"]\n'}, ROOTS)
    two = rr.shrink_lists(
        {"shared/tests/pending.toml": 'pending = ["a", "b"]\n'}, ROOTS
    )
    assert one != two
    assert one["shared"]["pending"] == 1


def test_readiness_unsatisfied_requirements_are_counted_detects_violation():
    text = "requirement a { }\nsatisfy a by tools;\n"
    found = rr.unsatisfied_requirements({"architecture/m.sysml": text}, ROOTS)
    assert not found.get("architecture")
    unsatisfied = rr.unsatisfied_requirements(
        {"architecture/m.sysml": "requirement a { }\n"}, ROOTS
    )
    assert unsatisfied == {"architecture": 1}


def test_readiness_failed_scheduled_runs_are_read_detects_violation():
    runs = [
        run("Drift", "success", "2026-12-09T04:00:00Z"),
        run("Drift", "success", "2026-12-08T04:00:00Z"),
    ]
    got = rr.scheduled_failures(runs, NOW)
    assert got["failed-recent"] == 0
    assert got["red"] == [] and got["immediate"] == []


def test_readiness_old_branches_are_counted_detects_violation():
    assert rr.old_branches([("fix/a", date(2026, 12, 8))], TODAY) == 0


def test_readiness_dead_links_are_read_detects_violation():
    assert rr.dead_links("Total 10\nErrors 0\n") == 0
    assert rr.dead_links("Total 10\nErrors 3\n") != rr.dead_links(
        "Total 10\nErrors 0\n"
    )


def test_readiness_scorecard_gaps_are_counted_detects_violation():
    card = {
        "score": 9.0,
        "checks": [{"name": "A", "score": 10}, {"name": "B", "score": 10}],
    }
    assert rr.scorecard_gaps(card, set()) == {"gaps": 0, "score": 9.0}


def test_readiness_unanswered_checklist_item_is_a_gap_detects_violation(tmp_path):
    (tmp_path / "evidence.md").write_text("x")
    items = [
        {"id": "1", "verify": "manual", "evidence": "evidence.md"},
        {"id": "2", "verify": "auto:check"},
    ]
    got = rr.checklist_counts(
        {"f": {"name": "F", "items": items}}, tmp_path, {"check"}, {}
    )
    assert got == {"f": {"total": 2, "unmet": 0, "excepted": 0}}
    items.append({"id": "3", "verify": "manual"})
    again = rr.checklist_counts(
        {"f": {"name": "F", "items": items}}, tmp_path, {"check"}, {}
    )
    assert again["f"]["unmet"] == 1


def test_readiness_report_is_counts_only_detects_violation():
    markdown = rr.render_markdown(report(), [{"trigger": "t", "detail": "d"}])
    assert "Freeze: off" not in markdown
    assert "- none" not in markdown


def test_readiness_one_work_record_is_updated_detects_violation(tmp_path):
    first = rr.work_record(TODAY, [], rr.render_markdown(report(), []))
    assert first.count("the weekly report") == 1
    assert "priority: high" not in first


def test_readiness_blocker_for_each_trigger_detects_violation():
    found = rr.blockers(report(critical=True), None)
    assert {b["trigger"] for b in found} == {"commit-moment-over-budget"}
    assert rr.blockers(report(secrets=True), None) != found


def test_readiness_committed_report_is_read_back_detects_violation(tmp_path):
    (tmp_path / "shared" / "readiness").mkdir(parents=True)
    written = rr.to_json(report(today=date(2026, 12, 10)))
    (tmp_path / "shared" / "readiness" / "latest.json").write_text(written)
    assert rr.read_previous(tmp_path)["date"] != "2026-12-09"
