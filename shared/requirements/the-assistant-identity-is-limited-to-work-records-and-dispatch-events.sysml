package TheAssistantIdentityIsLimitedToWorkRecordsAndDispatchEvents {
    private import Shared::*;
    private import Traceability::*;

    requirement theAssistantIdentityIsLimitedToWorkRecordsAndDispatchEvents {
        doc /* The identity of the assistant toward the code host shall carry only the permission to write work records through a branch and a pull request and to send dispatch events. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An assistant that can only propose records and signal events cannot approve or apply its own work."; status = RequirementStatus::proposed; }
        frame AssistantHoldsNoAdministratorPower::assistantHoldsNoAdministratorPower;
        subject tools : Toolchain;
    }

    satisfy theAssistantIdentityIsLimitedToWorkRecordsAndDispatchEvents by toolchain;

    verification def test_the_assistant_identity_is_limited_to_work_records_and_dispatch_events {
        subject tools : Toolchain;
        objective { verify theAssistantIdentityIsLimitedToWorkRecordsAndDispatchEvents; }
    }
}
