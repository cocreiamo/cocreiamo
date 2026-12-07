package WorkIndexEqualsGeneratorOutput {
    private import Shared::*;
    private import Traceability::*;

    requirement workIndexEqualsGeneratorOutput {
        doc /* The toolchain shall write the index of the work records from the
             * records where it is read and never commit it; the check fails on
             * a committed index and on a record that is not well formed. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A committed index is a file that every change to a record rewrites, so parallel changes conflict on it."; }
        subject tools : Toolchain;
    }

    satisfy workIndexEqualsGeneratorOutput by toolchain;

    verification def test_work_index_equals_generator_output {
        subject tools : Toolchain;
        objective { verify workIndexEqualsGeneratorOutput; }
    }
}
