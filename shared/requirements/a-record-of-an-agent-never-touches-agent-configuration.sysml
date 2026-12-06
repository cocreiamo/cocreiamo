package ARecordOfAnAgentNeverTouchesAgentConfiguration {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordOfAnAgentNeverTouchesAgentConfiguration {
        doc /* The dispatcher shall refuse to start a record whose touches
             * include a path of agent configuration and instead open a record
             * for the founder that asks for the change. */
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An autonomous agent never changes the mechanism that governs it."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute touchesIncludeAConfigurationGlob : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeTouchesIncludeAConfigurationGlob { touchesIncludeAConfigurationGlob implies runDoesNotStart }
        attribute diffTouchesConfigurationAnyway : ScalarValues::Boolean;
        attribute publisherRefusesTheDiff : ScalarValues::Boolean;
        require constraint edgeDiffTouchesConfigurationAnyway { diffTouchesConfigurationAnyway implies publisherRefusesTheDiff }
        attribute recordForTheFounderAlreadyExists : ScalarValues::Boolean;
        attribute noSecondRecordIsOpened : ScalarValues::Boolean;
        require constraint edgeRecordForTheFounderAlreadyExists { recordForTheFounderAlreadyExists implies noSecondRecordIsOpened }
    }

    satisfy aRecordOfAnAgentNeverTouchesAgentConfiguration by toolchain;

    verification def test_a_record_of_an_agent_never_touches_agent_configuration {
        subject tools : Toolchain;
        objective { verify aRecordOfAnAgentNeverTouchesAgentConfiguration; }
    }
}
