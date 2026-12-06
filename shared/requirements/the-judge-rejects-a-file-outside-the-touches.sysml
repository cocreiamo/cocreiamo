package TheJudgeRejectsAFileOutsideTheTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement theJudgeRejectsAFileOutsideTheTouches {
        doc /* The judge shall give a blocking finding to every file of the
             * diff that lies outside the touches of the record. */
        frame UnjudgedChange::unjudgedChange;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "The publishing job is a first net, and the judge is the independent second reading of the scope."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute diffIsInsideTheTouches : ScalarValues::Boolean;
        attribute noScopeFindingIsGiven : ScalarValues::Boolean;
        require constraint edgeDiffIsInsideTheTouches { diffIsInsideTheTouches implies noScopeFindingIsGiven }
        attribute publisherAcceptedAFileOutside : ScalarValues::Boolean;
        attribute judgeBlocks : ScalarValues::Boolean;
        require constraint edgePublisherAcceptedAFileOutside { publisherAcceptedAFileOutside implies judgeBlocks }
        attribute touchesChangedAfterTheRunStarted : ScalarValues::Boolean;
        attribute judgeReadsTheTouchesOfTheNamedRecordVersion : ScalarValues::Boolean;
        require constraint edgeTouchesChangedAfterTheRunStarted { touchesChangedAfterTheRunStarted implies judgeReadsTheTouchesOfTheNamedRecordVersion }
    }

    satisfy theJudgeRejectsAFileOutsideTheTouches by toolchain;

    verification def test_the_judge_rejects_a_file_outside_the_touches {
        subject tools : Toolchain;
        objective { verify theJudgeRejectsAFileOutsideTheTouches; }
    }
}
