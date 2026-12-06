package AnAgentPushesNothingToABranchAPersonPushedTo {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentPushesNothingToABranchAPersonPushedTo {
        doc /* An agent shall push no commit to a pull request branch after a
             * person pushed a commit to it. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A fix run that overwrites a person's edit destroys the work of the person."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute personEditedDuringReview : ScalarValues::Boolean;
        attribute fixRunDoesNotPush : ScalarValues::Boolean;
        require constraint edgePersonEditedDuringReview { personEditedDuringReview implies fixRunDoesNotPush }
        attribute personEditsAfterAnAgentFix : ScalarValues::Boolean;
        attribute agentStopsAndLabelsTheLot : ScalarValues::Boolean;
        require constraint edgePersonEditsAfterAnAgentFix { personEditsAfterAnAgentFix implies agentStopsAndLabelsTheLot }
        attribute headChangedUnderTheJudge : ScalarValues::Boolean;
        attribute verdictIsForTheJudgedCommitOnly : ScalarValues::Boolean;
        require constraint edgeHeadChangedUnderTheJudge { headChangedUnderTheJudge implies verdictIsForTheJudgedCommitOnly }
    }

    satisfy anAgentPushesNothingToABranchAPersonPushedTo by toolchain;

    verification def test_an_agent_pushes_nothing_to_a_branch_a_person_pushed_to {
        subject tools : Toolchain;
        objective { verify anAgentPushesNothingToABranchAPersonPushedTo; }
    }
}
