package ATriggerRecognisesAnAutomatedAccountOnlyByItsPermanentIdentifier {
    private import Shared::*;
    private import Traceability::*;

    requirement aTriggerRecognisesAnAutomatedAccountOnlyByItsPermanentIdentifier {
        doc /* A workflow that starts an agent from the actor of an event shall
             * recognise an automated account of the organization only by its
             * permanent identifier and never by its name. */
        frame UntrustedInstruction::untrustedInstruction;
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A name can be taken by another account after the automated account is renamed or deleted."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aTriggerRecognisesAnAutomatedAccountOnlyByItsPermanentIdentifier by toolchain;

    verification def test_a_trigger_recognises_an_automated_account_only_by_its_permanent_identifier {
        subject tools : Toolchain;
        objective { verify aTriggerRecognisesAnAutomatedAccountOnlyByItsPermanentIdentifier; }
    }
}
