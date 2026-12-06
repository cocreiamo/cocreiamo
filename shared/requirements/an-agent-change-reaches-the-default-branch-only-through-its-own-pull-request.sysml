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
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Integration by an agent would give one agent the means to merge what no judge read."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute agentTriesToMerge : ScalarValues::Boolean;
        attribute refusedByTheRuleset : ScalarValues::Boolean;
        require constraint edgeAgentTriesToMerge { agentTriesToMerge implies refusedByTheRuleset }
        attribute agentTriesToCombineTwoBranches : ScalarValues::Boolean;
        attribute refused : ScalarValues::Boolean;
        require constraint edgeAgentTriesToCombineTwoBranches { agentTriesToCombineTwoBranches implies refused }
        attribute twoLotsNeedOneChange : ScalarValues::Boolean;
        attribute oneLotIsOrderedAfterTheOther : ScalarValues::Boolean;
        require constraint edgeTwoLotsNeedOneChange { twoLotsNeedOneChange implies oneLotIsOrderedAfterTheOther }
    }

    satisfy anAgentChangeReachesTheDefaultBranchOnlyThroughItsOwnPullRequest by toolchain;

    verification def test_an_agent_change_reaches_the_default_branch_only_through_its_own_pull_request {
        subject tools : Toolchain;
        objective { verify anAgentChangeReachesTheDefaultBranchOnlyThroughItsOwnPullRequest; }
    }
}
