package AMessageToTheAssistantIsNeverLostAndArrivesAfterItsReturn {
    private import Shared::*;
    private import Traceability::*;

    requirement aMessageToTheAssistantIsNeverLostAndArrivesAfterItsReturn {
        doc /* The personal assistant of the founder shall hold every message sent to it while it is unreachable in a queue, lose none, and deliver each within the time that the threshold of this requirement names after the assistant is reachable again. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::quality; rationale = "The assistant lives on a personal machine that sleeps, so a message must wait for it and never be lost."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        assume constraint theAssistantRunsOnAPersonalMachineThatSleeps { doc /* The assistant runs on a personal machine of the founder that is sometimes asleep or off. */ }
        subject tools : PersonalAssistant;
        // A starting figure approved by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): the time from the moment the assistant is reachable again to the delivery of the oldest queued message; no measurement yet.
        attribute maxDeliverySeconds : ISQ::DurationValue = 300 [SI::s];
    }

    satisfy aMessageToTheAssistantIsNeverLostAndArrivesAfterItsReturn by assistant;

    verification def test_a_message_to_the_assistant_is_never_lost_and_arrives_after_its_return {
        subject tools : PersonalAssistant;
        objective { verify aMessageToTheAssistantIsNeverLostAndArrivesAfterItsReturn; }
    }
}
