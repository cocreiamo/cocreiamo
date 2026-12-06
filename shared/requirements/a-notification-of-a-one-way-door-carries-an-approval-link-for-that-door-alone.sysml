package ANotificationOfAOneWayDoorCarriesAnApprovalLinkForThatDoorAlone {
    private import Shared::*;
    private import Traceability::*;

    requirement aNotificationOfAOneWayDoorCarriesAnApprovalLinkForThatDoorAlone {
        doc /* A notification that asks for the approval of a one-way door shall carry a link that records the approval of that door and of no other. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder can approve from the notification without the approval reaching any other door."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aNotificationOfAOneWayDoorCarriesAnApprovalLinkForThatDoorAlone by toolchain;

    verification def test_a_notification_of_a_one_way_door_carries_an_approval_link_for_that_door_alone {
        subject tools : Toolchain;
        objective { verify aNotificationOfAOneWayDoorCarriesAnApprovalLinkForThatDoorAlone; }
    }
}
