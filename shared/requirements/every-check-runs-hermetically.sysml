package EveryCheckRunsHermetically {
    private import Shared::*;
    private import Traceability::*;

    requirement everyCheckRunsHermetically {
        doc /* Every build and check of the monorepo, third-party code excluded, shall run
             * with tools fetched by exact version and checksum, in a sandbox without network. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "The same commit gives the same result on every machine."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy everyCheckRunsHermetically by toolchain;

    verification def test_every_check_runs_hermetically {
        subject tools : Toolchain;
        objective { verify everyCheckRunsHermetically; }
    }
}
