package GeneratedFilesEqualTheGeneratorsOutput {
    private import Shared::*;
    private import Traceability::*;

    requirement generatedFilesEqualTheGeneratorsOutput {
        doc /* The generated files of the repository shall equal what the
             * generator writes from the sources, and the check fails on a
             * file edited by hand, missing, or left from a source that is
             * gone. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A generated file edited by hand is lost at the next generation."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy generatedFilesEqualTheGeneratorsOutput by toolchain;

    verification def test_generated_files_equal_the_generators_output {
        subject tools : Toolchain;
        objective { verify generatedFilesEqualTheGeneratorsOutput; }
    }
}
