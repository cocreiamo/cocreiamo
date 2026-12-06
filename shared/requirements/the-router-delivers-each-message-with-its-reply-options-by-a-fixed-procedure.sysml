package TheRouterDeliversEachMessageWithItsReplyOptionsByAFixedProcedure {
    private import Shared::*;
    private import Traceability::*;

    requirement theRouterDeliversEachMessageWithItsReplyOptionsByAFixedProcedure {
        doc /* The router shall deliver each message with its reply options to the recipient that its rules name, by a fixed procedure that calls no model. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::functional; rationale = "Delivery by a fixed procedure is predictable and can be tested."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Router;
    }

    satisfy theRouterDeliversEachMessageWithItsReplyOptionsByAFixedProcedure by router;

    verification def test_the_router_delivers_each_message_with_its_reply_options_by_a_fixed_procedure {
        subject tools : Router;
        objective { verify theRouterDeliversEachMessageWithItsReplyOptionsByAFixedProcedure; }
    }
}
