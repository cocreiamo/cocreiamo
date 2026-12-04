"""The check that every requirement of model/ has a source, and its companions."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mise-tasks" / "model"))
import model_sources as ms

GOOD_SOURCE = [{"kind": "decision", "decision": "2026-01-01-d1"}]


def faults(
    names, sources, applicabilities=None, verified=None, decisions=("2026-01-01-d1",)
):
    return ms.source_faults(
        set(names),
        sources,
        applicabilities or {},
        set(names) if verified is None else set(verified),
        set(decisions),
    )


class SourcesTest(unittest.TestCase):
    def test_every_requirement_has_a_source(self):
        self.assertEqual(ms.model_faults(), [])

    def test_every_requirement_has_a_source_detects_violation(self):
        self.assertEqual(faults(["a"], {"a": GOOD_SOURCE}), [])
        self.assertEqual(
            faults(["a"], {}), ["a: no source (kind clause, stakeholder or decision)"]
        )

    def test_a_decision_source_names_a_file_detects_violation(self):
        bad = {"a": [{"kind": "decision", "decision": "2026-01-01-missing"}]}
        self.assertEqual(
            faults(["a"], bad), ["a: no file decisions/2026-01-01-missing.md"]
        )

    def test_a_stakeholder_source_names_a_requirement_detects_violation(self):
        good = {"b": GOOD_SOURCE, "a": [{"kind": "stakeholder", "stakeholder": "b"}]}
        self.assertEqual(faults(["a", "b"], good), [])
        bad = {"a": [{"kind": "stakeholder", "stakeholder": "nobody"}]}
        self.assertEqual(len(faults(["a"], bad)), 1)

    def test_a_clause_source_has_applicability_and_rationale_detects_violation(self):
        clause = {"a": [{"kind": "clause", "standard": "S", "clause": "1"}]}
        ok = {"a": {"applicability": "applies", "rationale": "it is used"}}
        self.assertEqual(faults(["a"], clause, ok), [])
        self.assertEqual(
            faults(["a"], clause), ["a: a clause source needs an applicability"]
        )
        empty = {"a": {"applicability": "applies", "rationale": " "}}
        self.assertEqual(
            faults(["a"], clause, empty), ["a: an applicability needs a rationale"]
        )
        incomplete = {"a": [{"kind": "clause", "standard": "S"}]}
        self.assertIn("a: a clause source has no clause", faults(["a"], incomplete, ok))

    def test_every_requirement_is_verified_detects_violation(self):
        self.assertEqual(
            faults(["a"], {"a": GOOD_SOURCE}, verified=[]), ["a: nothing verifies it"]
        )

    def test_matrix_lists_clauses_by_standard(self):
        sources = {
            "a": [{"kind": "clause", "standard": "S", "clause": "2"}],
            "b": GOOD_SOURCE,
        }
        text = ms.matrix_text(sources, {"a": {"applicability": "applies"}}, {"a": {}})
        self.assertIn("| 2 | applies | a | yes |", text)
        self.assertNotIn("| b |", text)


if __name__ == "__main__":
    unittest.main()
