package TheBuildNeverChangesTheModuleLockFile {
    private import Shared::*;
    private import Traceability::*;

    requirement theBuildNeverChangesTheModuleLockFile {
        doc /* A build shall fail when it would change the module lock file. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A build that rewrites its lock file hides a change of dependencies."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy theBuildNeverChangesTheModuleLockFile by toolchain;

    verification def test_the_build_never_changes_the_module_lock_file {
        subject tools : Toolchain;
        objective { verify theBuildNeverChangesTheModuleLockFile; }
    }
}
