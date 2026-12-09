package AGeneratedFileIsNotEditedByTwoChanges {
    private import Shared::*;
    private import Traceability::*;

    requirement aGeneratedFileIsNotEditedByTwoChanges {
        doc /* The toolchain shall write a file that a generator makes from other
             * files, and that is only read, where it is read, and never commit
             * it, so that two changes never edit it; the register of the
             * committed files that carry a generated marker in their first two
             * lines only becomes shorter. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-ci-and-checks-run-in-parallel-and-generated-files-are-not-committed"; }
        @Characteristics { type = RequirementType::quality; rationale = "Every change that adds a record rewrote the same index, so parallel changes conflicted on it."; }
        subject tools : Toolchain;
    }

    satisfy aGeneratedFileIsNotEditedByTwoChanges by toolchain;

    verification def test_a_generated_file_is_not_edited_by_two_changes {
        subject tools : Toolchain;
        objective { verify aGeneratedFileIsNotEditedByTwoChanges; }
    }
}
