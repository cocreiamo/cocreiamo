package UpdateRegeneratesTheFilesAfterTheLocks {
    private import Shared::*;
    private import Traceability::*;

    requirement updateRegeneratesTheFilesAfterTheLocks {
        doc /* The update task shall regenerate the generated files after it
             * refreshes every lock file. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::functional; rationale = "A generated file made from an old lock file is out of date the moment it is written."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy updateRegeneratesTheFilesAfterTheLocks by toolchain;

    verification def test_update_regenerates_the_files_after_the_locks {
        subject tools : Toolchain;
        objective { verify updateRegeneratesTheFilesAfterTheLocks; }
    }
}
