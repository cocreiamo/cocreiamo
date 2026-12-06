package EveryInstallReadsItsLockFile {
    private import Shared::*;
    private import Traceability::*;

    requirement everyInstallReadsItsLockFile {
        doc /* Every workflow and task that installs packages shall install
             * from the lock file. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An install that ignores the lock file gives another result on every machine."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy everyInstallReadsItsLockFile by toolchain;

    verification def test_every_install_reads_its_lock_file {
        subject tools : Toolchain;
        objective { verify everyInstallReadsItsLockFile; }
    }
}
