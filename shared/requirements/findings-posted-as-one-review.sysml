package FindingsPostedAsOneReview {
    private import Shared::*;
    private import Traceability::*;

    requirement findingsPostedAsOneReview {
        doc /* The command that posts findings shall take the pull
             * request and the full commit the judge read, refuse a
             * finding that is not of the checked form and a commit
             * that is not one of that pull request, posting nothing,
             * and post the rest as one review of type comment on the
             * judged commit, a finding whose line is outside the diff
             * or on a submodule going into the body with its path and
             * line. When the head has moved after the judgement, every
             * finding goes into the body under a heading that says so,
             * and the command exits non-zero. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::functional; rationale = "One review per commit keeps findings tied to the commit that was judged."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame WhoeverJudgesAChangeIsIndependentOfWhoeverWroteIt::whoeverJudgesAChangeIsIndependentOfWhoeverWroteIt;
        subject tools : Toolchain;
    }

    satisfy findingsPostedAsOneReview by toolchain;

    verification def test_findings_posted_as_one_review {
        subject tools : Toolchain;
        objective { verify findingsPostedAsOneReview; }
    }
}
