package EveryInstalledHookNamesATaskThatExists {
    private import Shared::*;
    private import Traceability::*;

    requirement everyInstalledHookNamesATaskThatExists {
        doc /* Each git hook that the setup installs shall name a task that
             * exists. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::functional; rationale = "A hook that names a missing task fails every commit of the checkout."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyInstalledHookNamesATaskThatExists by toolchain;

    verification def test_every_installed_hook_names_a_task_that_exists_every_hook {
        subject tools : Toolchain;
        objective { verify everyInstalledHookNamesATaskThatExists; }
    }

    verification def test_every_installed_hook_names_a_task_that_exists {
        subject tools : Toolchain;
        objective { verify everyInstalledHookNamesATaskThatExists; }
    }
}
