package TheJobThatPublishesRefusesAFileOutsideTheTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement theJobThatPublishesRefusesAFileOutsideTheTouches {
        doc /* The job that publishes the branch of an agent shall refuse a
             * diff that changes, adds, deletes or renames a file outside the
             * touches of the record. */
        frame SelfModification::selfModification;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A change outside the declared scope collides with parallel work and escapes the review that the scope implies."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        assume constraint touchesArePathPatterns { doc /* The touches of a record are patterns of paths of the repository that a program can compare. */ }
        assume constraint generatedPathsAreListedInThePolicy { doc /* A generated file that follows a changed source is allowed only when the factory policy lists its path. */ }
    }

    satisfy theJobThatPublishesRefusesAFileOutsideTheTouches by toolchain;

    verification def test_the_job_that_publishes_refuses_a_file_outside_the_touches {
        subject tools : Toolchain;
        objective { verify theJobThatPublishesRefusesAFileOutsideTheTouches; }
    }
}
