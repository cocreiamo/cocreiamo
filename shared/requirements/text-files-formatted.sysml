package TextFilesFormatted {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R10'> textFilesFormatted {
        doc /* Every Markdown, YAML and JSON file shall be in the
             * canonical format of the formatter. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "One canonical format keeps diffs about content."; priority = Priority::desirable; stability = Stability::stable; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy textFilesFormatted by toolchain;

    verification def test_R10_text_files_formatted {
        subject tools : Toolchain;
        objective { verify textFilesFormatted; }
    }
}
