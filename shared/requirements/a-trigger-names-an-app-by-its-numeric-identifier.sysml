package ATriggerNamesAnAppByItsNumericIdentifier {
    private import Shared::*;
    private import Traceability::*;

    requirement aTriggerNamesAnAppByItsNumericIdentifier {
        doc /* A workflow that starts an agent from the actor of an event shall
             * identify an App only by its numeric identifier. */
        frame UntrustedInstruction::untrustedInstruction;
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A name or a bot suffix can be taken by another account after the App is renamed or deleted."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute appNameIsDangling : ScalarValues::Boolean;
        attribute eventIsIgnored : ScalarValues::Boolean;
        require constraint edgeAppNameIsDangling { appNameIsDangling implies eventIsIgnored }
        attribute actorHasTheBotSuffixOnly : ScalarValues::Boolean;
        require constraint edgeActorHasTheBotSuffixOnly { actorHasTheBotSuffixOnly implies eventIsIgnored }
        attribute identifierListIsEmpty : ScalarValues::Boolean;
        attribute noAgentStarts : ScalarValues::Boolean;
        require constraint edgeIdentifierListIsEmpty { identifierListIsEmpty implies noAgentStarts }
    }

    satisfy aTriggerNamesAnAppByItsNumericIdentifier by toolchain;

    verification def test_a_trigger_names_an_app_by_its_numeric_identifier {
        subject tools : Toolchain;
        objective { verify aTriggerNamesAnAppByItsNumericIdentifier; }
    }
}
