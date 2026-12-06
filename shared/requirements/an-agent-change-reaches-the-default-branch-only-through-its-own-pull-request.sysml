package AnAgentChangeReachesTheDefaultBranchOnlyThroughItsOwnPullRequest {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentChangeReachesTheDefaultBranchOnlyThroughItsOwnPullRequest {
        doc /* The identity of an agent shall have no right to write to the
             * default branch, to merge, or to rebase or combine the branch of
             * another agent. */
        frame UnjudgedChange::unjudgedChange;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::review; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Integration by an agent would give one agent the means to merge what no judge read."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Complements anAutonomousAgentActsOnlyUnderItsOwnIdentity, which says whose identity an agent uses; this says what that identity may write.
    }

    satisfy anAgentChangeReachesTheDefaultBranchOnlyThroughItsOwnPullRequest by toolchain;

    verification def test_an_agent_change_reaches_the_default_branch_only_through_its_own_pull_request {
        subject tools : Toolchain;
        objective { verify anAgentChangeReachesTheDefaultBranchOnlyThroughItsOwnPullRequest; }
    }
}
