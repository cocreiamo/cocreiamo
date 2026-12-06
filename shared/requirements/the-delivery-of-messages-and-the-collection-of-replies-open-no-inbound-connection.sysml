package TheDeliveryOfMessagesAndTheCollectionOfRepliesOpenNoInboundConnection {
    private import Shared::*;
    private import Traceability::*;

    requirement theDeliveryOfMessagesAndTheCollectionOfRepliesOpenNoInboundConnection {
        doc /* The delivery of messages and the collection of replies shall open no inbound connection to any part of the organization. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An inbound connection is an entry for an attacker that the founder's messages do not need."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Router;
    }

    satisfy theDeliveryOfMessagesAndTheCollectionOfRepliesOpenNoInboundConnection by router;

    verification def test_the_delivery_of_messages_and_the_collection_of_replies_open_no_inbound_connection {
        subject tools : Router;
        objective { verify theDeliveryOfMessagesAndTheCollectionOfRepliesOpenNoInboundConnection; }
    }
}
