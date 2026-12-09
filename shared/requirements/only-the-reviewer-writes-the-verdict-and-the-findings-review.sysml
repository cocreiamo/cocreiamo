package OnlyTheReviewerWritesTheVerdictAndTheFindingsReview {
    private import Shared::*;
    private import Traceability::*;

    requirement onlyTheReviewerWritesTheVerdictAndTheFindingsReview {
        doc /* Only the reviewer of a lot shall write its verdict and its
             * findings review, never its author. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An author who writes the verdict judges its own work."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame WhoeverJudgesAChangeIsIndependentOfWhoeverWroteIt::whoeverJudgesAChangeIsIndependentOfWhoeverWroteIt;
        subject tools : Toolchain;
    }

    satisfy onlyTheReviewerWritesTheVerdictAndTheFindingsReview by toolchain;

    verification def test_only_the_reviewer_writes_the_verdict_and_the_findings_review {
        subject tools : Toolchain;
        objective { verify onlyTheReviewerWritesTheVerdictAndTheFindingsReview; }
    }
}
