package TheAssistantIdentityCarriesOnlyThePermissionsToProposeRecordsAndSignalEvents {
    private import Shared::*;
    private import Traceability::*;

    requirement theAssistantIdentityCarriesOnlyThePermissionsToProposeRecordsAndSignalEvents {
        doc /* The identity of the assistant toward the code of the organization shall carry only the permissions to propose a change to a work record and to signal an event. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An assistant that can only propose records and signal events cannot approve or apply its own work."; status = RequirementStatus::proposed; }
        frame AssistantHoldsNoAdministratorPower::assistantHoldsNoAdministratorPower;
        subject tools : PersonalAssistant;
    }

    satisfy theAssistantIdentityCarriesOnlyThePermissionsToProposeRecordsAndSignalEvents by assistant;

    verification def test_the_assistant_identity_carries_only_the_permissions_to_propose_records_and_signal_events {
        subject tools : PersonalAssistant;
        objective { verify theAssistantIdentityCarriesOnlyThePermissionsToProposeRecordsAndSignalEvents; }
    }
}
