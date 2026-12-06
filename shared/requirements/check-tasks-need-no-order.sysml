package CheckTasksNeedNoOrder {
    private import Shared::*;
    private import Traceability::*;

    requirement checkTasksNeedNoOrder {
        doc /* The checks of a moment shall run together: the task named check of
             * the root and the task that checks what spans the folders list their
             * checks as dependencies, and no check is listed to run after another.
             * A folder whose check task still lists commands in sequence is named
             * in a register that may only become shorter. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-ci-and-checks-run-in-parallel-and-generated-files-are-not-committed"; }
        @Characteristics { type = RequirementType::quality; rationale = "Checks that share no file wait for nothing, so the wait of a person or an agent is the longest check and not the sum."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy checkTasksNeedNoOrder by toolchain;

    verification def test_check_tasks_need_no_order {
        subject tools : Toolchain;
        objective { verify checkTasksNeedNoOrder; }
    }
}
