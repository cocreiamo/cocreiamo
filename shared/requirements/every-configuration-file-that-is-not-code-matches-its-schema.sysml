package EveryConfigurationFileThatIsNotCodeMatchesItsSchema {
    private import Shared::*;
    private import Traceability::*;

    requirement everyConfigurationFileThatIsNotCodeMatchesItsSchema {
        doc /* The checks shall fail when a Worker configuration, or a plain JSON or YAML file at
             * the top of the infrastructure folder, is governed by no schema or does not match
             * its schema. An encrypted file is never read. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A misspelled key in a file a unit or a Worker reads is found by the schema on the commit, not by a failed apply."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyConfigurationFileThatIsNotCodeMatchesItsSchema by toolchain;

    verification def test_every_configuration_file_that_is_not_code_matches_its_schema {
        subject tools : Toolchain;
        objective { verify everyConfigurationFileThatIsNotCodeMatchesItsSchema; }
    }
}
