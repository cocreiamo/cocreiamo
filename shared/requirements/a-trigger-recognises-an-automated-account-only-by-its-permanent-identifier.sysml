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
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A name can be taken by another account after the automated account is renamed or deleted."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aTriggerRecognisesAnAutomatedAccountOnlyByItsPermanentIdentifier by toolchain;

    verification def test_a_trigger_recognises_an_automated_account_only_by_its_permanent_identifier {
        subject tools : Toolchain;
        objective { verify aTriggerRecognisesAnAutomatedAccountOnlyByItsPermanentIdentifier; }
    }
}
