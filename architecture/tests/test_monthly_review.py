"""The monthly review of the processes and of the risks (theMonthlyReviewIsPreparedByAScheduledJob)."""

import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE / "mise-tasks" / "review"))
import monthly_review as mr

SHARED = HERE.parent / "shared"
sys.path.insert(0, str(SHARED / "mise-tasks" / "work"))
import work_tool as wt

RISK = '---\nid: "r"\ntitle: "One risk"\ntype: risk\nstate: open\nowner: founder\n---\n\n# One risk\n'
CLOSED = RISK.replace("state: open", "state: closed")
GAP_ITEM = '---\ntype: work-item\nstate: open\nowner: founder\nauthor: a\ncreated: "2026-12-03"\n---\n'
INCIDENT = GAP_ITEM.replace("work-item", "incident").replace("2026-12-03", "2026-12-04")


class ReviewTest(unittest.TestCase):
    def test_the_measures_are_the_latest_row_of_each_measure(self):
        rows = [
            {"week": "2026-W48", "measure": "lead", "value": "3"},
            {"week": "2026-W49", "measure": "lead", "value": "2"},
        ]
        self.assertEqual(mr.latest_measures(rows), [("lead", "2026-W49", "2")])
        self.assertIn("lead: 2", mr.measures_text(rows))
        self.assertIn("No measure", mr.measures_text([]))

    def test_only_open_risks_are_listed(self):
        self.assertEqual(
            mr.open_risks([("a", RISK), ("b", CLOSED)]), [("a", "One risk")]
        )

    def test_gaps_and_waiting_work_are_counted(self):
        records = [
            ("2026-12-03-gap-one", GAP_ITEM),
            ("2026-12-03-other", GAP_ITEM),
            ("2026-12-03-later", GAP_ITEM.replace("open", "future")),
        ]
        self.assertEqual(mr.work_summary(records), (["2026-12-03-gap-one"], 2, 1))

    def test_the_incidents_of_the_month_are_found(self):
        records = [
            ("2026-12-04-x", INCIDENT),
            ("2026-11-04-y", INCIDENT.replace("2026-12", "2026-11")),
        ]
        self.assertEqual(
            mr.of_the_month(records, "2026-12", ("incident",)), ["2026-12-04-x"]
        )

    def test_the_decisions_of_the_month_are_found(self):
        self.assertEqual(
            mr.decisions_of(["2026-12-01-a", "2026-11-30-b"], "2026-12"),
            ["2026-12-01-a"],
        )

    def test_a_month_has_one_record(self):
        made = mr.record_for("2026-12-06", [], [], [], [])
        stem, text = made
        self.assertEqual(wt.record_faults(stem, text), [])
        self.assertIsNone(mr.record_for("2026-12-20", [], [], [(stem, text)], []))

    def test_a_month_has_one_record_detects_violation(self):
        made = mr.record_for("2026-12-06", [], [], [], [])
        self.assertIsNotNone(mr.record_for("2027-01-06", [], [], [made], []))

    def test_run_writes_the_record_once(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for name in (
                "work",
                "architecture/decisions",
                "architecture/risks",
                "architecture/metrics",
            ):
                (root / name).mkdir(parents=True)
            (root / "architecture/risks/r.md").write_text(RISK)
            (root / "architecture/decisions/2026-12-02-d.md").write_text("x")
            self.assertEqual(mr.run(root, "2026-12-06"), 0)
            written = list((root / "work").glob("*.md"))
            self.assertEqual(len(written), 1)
            text = written[0].read_text()
            self.assertIn("One risk", text)
            self.assertIn("2026-12-02-d", text)
            mr.run(root, "2026-12-07")
            self.assertEqual(len(list((root / "work").glob("*.md"))), 1)
            mr.run(root, "2027-01-07", dry_run=True)
            self.assertEqual(len(list((root / "work").glob("*.md"))), 1)


if __name__ == "__main__":
    unittest.main()
