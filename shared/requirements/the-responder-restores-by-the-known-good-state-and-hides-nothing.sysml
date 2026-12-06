package TheResponderRestoresByTheKnownGoodStateAndHidesNothing {
    private import Shared::*;
    private import Traceability::*;

    requirement theResponderRestoresByTheKnownGoodStateAndHidesNothing {
        doc /* The responder to an incident shall restore service by reverting or redeploying the last state that worked through the pipeline, never by deleting evidence or rewriting history. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-rules-are-written-by-the-agents-and-reviewed-by-the-founder"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A new idea under pressure adds a second fault, and hidden evidence stops the lesson."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy theResponderRestoresByTheKnownGoodStateAndHidesNothing by toolchain;

    verification def test_the_responder_restores_by_the_known_good_state_and_hides_nothing {
        subject tools : Toolchain;
        objective { verify theResponderRestoresByTheKnownGoodStateAndHidesNothing; }
    }
}
