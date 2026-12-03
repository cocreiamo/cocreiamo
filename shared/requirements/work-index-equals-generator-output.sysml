package WorkIndexEqualsGeneratorOutput {
    private import Shared::*;
    private import Traceability::*;

    requirement workIndexEqualsGeneratorOutput {
        doc /* The index of the work records shall equal what the generator
             * writes from the records, and the check fails on an index
             * edited by hand, missing or left from a record that is gone. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An index edited by hand drifts from the records."; }
        subject tools : Toolchain;
    }

    satisfy workIndexEqualsGeneratorOutput by toolchain;

    verification def test_work_index_equals_generator_output {
        subject tools : Toolchain;
        objective { verify workIndexEqualsGeneratorOutput; }
    }
}
