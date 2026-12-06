package TheRouterDeliversEachMessageWithoutAModelOrAnOpenPort {
    private import Shared::*;
    private import Traceability::*;

    requirement theRouterDeliversEachMessageWithoutAModelOrAnOpenPort {
        doc /* The router shall deliver each message and its reply buttons from a workflow, deterministically, with no model and no open inbound port, and the assistant reads the replies by polling the messaging service. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::functional; rationale = "Delivery without a model or an inbound port is predictable and has no entry for an attacker."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theRouterDeliversEachMessageWithoutAModelOrAnOpenPort by toolchain;

    verification def test_the_router_delivers_each_message_without_a_model_or_an_open_port {
        subject tools : Toolchain;
        objective { verify theRouterDeliversEachMessageWithoutAModelOrAnOpenPort; }
    }
}
