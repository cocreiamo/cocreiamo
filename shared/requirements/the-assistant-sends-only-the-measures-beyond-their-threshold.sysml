package TheAssistantSendsOnlyTheMeasuresBeyondTheirThreshold {
    private import Shared::*;
    private import Traceability::*;

    requirement theAssistantSendsOnlyTheMeasuresBeyondTheirThreshold {
        doc /* The assistant shall send the founder only the measures that are beyond their threshold, once for each week, and never the whole series nor a measure whose threshold is empty. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-status-portal-and-no-backstage"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder is told what needs attention and nothing else."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : PersonalAssistant;
    }

    satisfy theAssistantSendsOnlyTheMeasuresBeyondTheirThreshold by assistant;

    verification def test_the_assistant_sends_only_the_measures_beyond_their_threshold {
        subject tools : PersonalAssistant;
        objective { verify theAssistantSendsOnlyTheMeasuresBeyondTheirThreshold; }
    }
}
