package APushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress {
    private import Shared::*;
    private import Traceability::*;

    requirement aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress {
        doc /* The session hook shall refuse a push of a branch, and the return of its pull request to draft, while a run of the heavy suite of that branch is in progress, naming the run to wait for. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::functional; rationale = "A push or a return to draft cancels a heavy run and throws away minutes of build."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress by toolchain;

    verification def test_a_push_is_refused_while_a_heavy_run_of_the_branch_is_in_progress {
        subject tools : Toolchain;
        objective { verify aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress; }
    }
}
