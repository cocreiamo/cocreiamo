package DoorCommandIsRefusedWithoutSessionDecision {
    private import Shared::*;
    private import Traceability::*;

    requirement doorCommandIsRefusedWithoutSessionDecision {
        doc /* The session hook shall refuse a command that matches a one-way
             * door unless a decision that authorises that door for the
             * session exists. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::functional; rationale = "A one-way door must pass the founder's decision before it is opened."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy doorCommandIsRefusedWithoutSessionDecision by toolchain;

    verification def test_door_command_is_refused_without_session_decision {
        subject tools : Toolchain;
        objective { verify doorCommandIsRefusedWithoutSessionDecision; }
    }
}
