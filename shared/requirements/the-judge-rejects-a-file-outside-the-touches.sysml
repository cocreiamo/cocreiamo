package TheJudgeRejectsAFileOutsideTheTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement theJudgeRejectsAFileOutsideTheTouches {
        doc /* The judge shall give a blocking finding to every file of the
             * diff that lies outside the touches of the record version that
             * the pull request names. */
        frame UnjudgedChange::unjudgedChange;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "The publishing job is a first net, and the judge is the independent second reading of the scope."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Complements onlyTheReviewerWritesTheVerdictAndTheFindingsReview and theJudgeOfALotNeverFixesWhatItFinds; this one names the scope finding.
    }

    satisfy theJudgeRejectsAFileOutsideTheTouches by toolchain;

    verification def test_the_judge_rejects_a_file_outside_the_touches {
        subject tools : Toolchain;
        objective { verify theJudgeRejectsAFileOutsideTheTouches; }
    }
}
