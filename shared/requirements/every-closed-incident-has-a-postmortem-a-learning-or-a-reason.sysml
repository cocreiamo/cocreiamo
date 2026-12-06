package EveryClosedIncidentHasAPostmortemALearningOrAReason {
    private import Shared::*;
    private import Traceability::*;

    requirement everyClosedIncidentHasAPostmortemALearningOrAReason {
        doc /* The records check shall fail a closed incident record that no postmortem names,
             * that no learning cites and whose Log has no line giving the reason a postmortem
             * was not needed. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.8"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An incident that leaves no record of what it taught cannot feed the review of the processes."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy everyClosedIncidentHasAPostmortemALearningOrAReason by toolchain;

    verification def test_every_closed_incident_has_a_postmortem_a_learning_or_a_reason {
        subject tools : Toolchain;
        objective { verify everyClosedIncidentHasAPostmortemALearningOrAReason; }
    }
}
