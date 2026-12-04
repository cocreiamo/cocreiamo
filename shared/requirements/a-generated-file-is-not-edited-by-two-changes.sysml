package AGeneratedFileIsNotEditedByTwoChanges {
    private import Shared::*;
    private import Traceability::*;

    requirement aGeneratedFileIsNotEditedByTwoChanges {
        doc /* A file that a generator writes from other files and that is only
             * read shall be generated where it is read and not committed, so
             * that two changes never edit it. A committed file that carries a
             * generated marker in its first two lines shall be named in a
             * register that may only become shorter. */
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
