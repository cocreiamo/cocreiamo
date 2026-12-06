package IncidentIsRecordedBeforeAnyFixAndClosedWithAProtection {
    private import Shared::*;
    private import Traceability::*;

    requirement incidentIsRecordedBeforeAnyFixAndClosedWithAProtection {
        doc /* The responder shall record an incident before any fix is
             * made, and closes its postmortem only when a protection
             * against its recurrence exists. The check reads the state, the
             * incident and the protection of each postmortem: a closed one
             * names its protection, and its incident record exists; that the
             * record came before the fix is for the review. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-new-preventive-and-technology-skills-are-approved"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An incident closed without a protection will recur."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC 20000-1:2018"; clause = "8.6"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy incidentIsRecordedBeforeAnyFixAndClosedWithAProtection by toolchain;

    verification def test_incident_is_recorded_before_any_fix_and_closed_with_a_protection {
        subject tools : Toolchain;
        objective { verify incidentIsRecordedBeforeAnyFixAndClosedWithAProtection; }
    }
}
