package TomlFilesFormatted {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R11'> tomlFilesFormatted {
        doc /* Every TOML file that the repository writes shall be in
             * the canonical format of the TOML formatter. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "One canonical format keeps diffs about content."; priority = Priority::desirable; stability = Stability::stable; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy tomlFilesFormatted by toolchain;

    verification def test_R11_toml_files_formatted {
        subject tools : Toolchain;
        objective { verify tomlFilesFormatted; }
    }
}
