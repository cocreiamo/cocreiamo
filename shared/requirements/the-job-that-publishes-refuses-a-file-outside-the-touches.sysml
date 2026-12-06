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
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute fileIsRenamedOutOfTheTouches : ScalarValues::Boolean;
        attribute diffIsRefused : ScalarValues::Boolean;
        require constraint edgeFileIsRenamedOutOfTheTouches { fileIsRenamedOutOfTheTouches implies diffIsRefused }
        attribute fileIsGeneratedFromAllowedSources : ScalarValues::Boolean;
        attribute diffIsAcceptedOnlyIfTheGeneratedPathIsListed : ScalarValues::Boolean;
        require constraint edgeFileIsGeneratedFromAllowedSources { fileIsGeneratedFromAllowedSources implies diffIsAcceptedOnlyIfTheGeneratedPathIsListed }
        attribute recordDeclaresNoTouches : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeRecordDeclaresNoTouches { recordDeclaresNoTouches implies runDoesNotStart }
        attribute diffDeletesAFile : ScalarValues::Boolean;
        attribute diffIsRefusedWhenOutside : ScalarValues::Boolean;
        require constraint edgeDiffDeletesAFile { diffDeletesAFile implies diffIsRefusedWhenOutside }
    }

    satisfy theJobThatPublishesRefusesAFileOutsideTheTouches by toolchain;

    verification def test_the_job_that_publishes_refuses_a_file_outside_the_touches {
        subject tools : Toolchain;
        objective { verify theJobThatPublishesRefusesAFileOutsideTheTouches; }
    }
}
