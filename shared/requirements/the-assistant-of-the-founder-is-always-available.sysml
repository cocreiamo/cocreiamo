package TheAssistantOfTheFounderIsAlwaysAvailable {
    private import Shared::*;
    private import Traceability::*;

    requirement theAssistantOfTheFounderIsAlwaysAvailable {
        doc /* The personal assistant of the founder shall run as a service that is available at every moment, on a runtime kept at a version its supplier supports. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo"; }
        @Characteristics { type = RequirementType::quality; rationale = "An assistant that is down cannot tell the founder the state or take an answer."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theAssistantOfTheFounderIsAlwaysAvailable by toolchain;

    verification def test_the_assistant_of_the_founder_is_always_available {
        subject tools : Toolchain;
        objective { verify theAssistantOfTheFounderIsAlwaysAvailable; }
    }
}
