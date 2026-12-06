package AClaimWhoseRunEndedBeforeTheAuthorBeganIsReleased {
    private import Shared::*;
    private import Traceability::*;

    requirement aClaimWhoseRunEndedBeforeTheAuthorBeganIsReleased {
        doc /* The dispatcher shall release the claim of a record when the run
             * that claimed it ended before the author began. */
        frame CollidingWork::collidingWork;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A claim that nobody works on blocks the record for ever."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aClaimWhoseRunEndedBeforeTheAuthorBeganIsReleased by toolchain;

    verification def test_a_claim_whose_run_ended_before_the_author_began_is_released {
        subject tools : Toolchain;
        objective { verify aClaimWhoseRunEndedBeforeTheAuthorBeganIsReleased; }
    }
}
