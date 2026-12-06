package EveryShellScriptIsLinted {
    private import Shared::*;
    private import Traceability::*;

    requirement everyShellScriptIsLinted {
        doc /* The lint command of a folder shall list every shell script of a
             * task or a hook of that folder. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::quality; rationale = "A script that the list leaves out is never linted, however many the folder holds."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyShellScriptIsLinted by toolchain;

    verification def test_every_shell_script_is_linted {
        subject tools : Toolchain;
        objective { verify everyShellScriptIsLinted; }
    }
}
