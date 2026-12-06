"""The check that every requirement of model/ has a source, and its companions."""

import sys
import unittest
from pathlib import Path
from typing import ClassVar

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
        for kind in ("applies", "tailored", "notApplicable", "toDecide"):
            held = {"a": {"applicability": kind, "rationale": "it is used"}}
            self.assertEqual(faults(["a"], clause, held), [], kind)
        wrong = {"a": {"applicability": "maybe", "rationale": "it is used"}}
        self.assertEqual(
            faults(["a"], clause, wrong), ["a: a clause source needs an applicability"]
        )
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


class MatrixTest(unittest.TestCase):
    CLAUSES: ClassVar[dict] = {
        "b": [{"kind": "clause", "standard": "ISO 27001", "clause": "A.5.2"}],
        "a": [{"kind": "clause", "standard": "ISO 27001", "clause": "A.5.1"}],
        "c": [{"kind": "clause", "standard": "GDPR", "clause": "Art. 5"}],
        "d": [{"kind": "decision", "decision": "2026-01-01-d1"}],
    }
    APPLICABILITIES: ClassVar[dict] = {n: {"applicability": "applies"} for n in "abc"}

    def test_the_matrix_has_one_table_per_standard_and_one_row_per_clause(self):
        text = ms.matrix_text(self.CLAUSES, self.APPLICABILITIES, {"a": {}})
        self.assertEqual(
            [l for l in text.splitlines() if l.startswith("## ")],
            ["## GDPR", "## ISO 27001"],
        )
        self.assertIn("| A.5.1 | applies | a | yes |", text)
        self.assertIn("| A.5.2 | applies | b |  |", text)
        self.assertLess(
            text.index("A.5.1"), text.index("A.5.2"), "rows are in clause order"
        )

    def test_a_requirement_that_is_not_a_clause_is_not_in_the_matrix(self):
        text = ms.matrix_text(self.CLAUSES, self.APPLICABILITIES, {})
        self.assertNotIn("| d |", text)

    def test_the_matrix_is_the_same_whatever_order_the_model_lists_requirements_in(
        self,
    ):
        reordered = dict(reversed(list(self.CLAUSES.items())))
        self.assertEqual(
            ms.matrix_text(self.CLAUSES, self.APPLICABILITIES, {}),
            ms.matrix_text(reordered, self.APPLICABILITIES, {}),
        )

    @staticmethod
    def copies_in(root):
        generated = "| Clause | Applies? | Requirement | Example |"
        return [
            str(path)
            for path in Path(root).rglob("*.md")
            if ".cache" not in path.parts and generated in path.read_text()
        ]

    def test_the_matrix_is_a_view_no_file_of_the_repository_holds_it(self):
        self.assertEqual(
            self.copies_in(ms.ROOT),
            [],
            "the matrix is printed by `model:matrix`, never written by hand",
        )

    def test_the_matrix_is_a_view_detects_a_copy_kept_by_hand(self):
        import tempfile

        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / "matrix.md").write_text(
                ms.matrix_text(self.CLAUSES, self.APPLICABILITIES, {})
            )
            self.assertEqual(len(self.copies_in(folder)), 1)


if __name__ == "__main__":
    unittest.main()
