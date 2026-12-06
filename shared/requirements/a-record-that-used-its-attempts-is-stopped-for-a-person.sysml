package ARecordThatUsedItsAttemptsIsStoppedForAPerson {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordThatUsedItsAttemptsIsStoppedForAPerson {
        doc /* The dispatcher shall stop a record whose runs reached the
             * attempt limit and open a record that asks a person to decide. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A record that fails again and again spends the budget without end and must come to a person."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal awaiting the founder's answer (open question 2); no measurement and no evidence yet, the figure is a starting value. An attempt is an author run that failed, a lot that got a blocking verdict, or a judge run that ended without a verdict.
        attribute maxAttemptsPerRecord : ScalarValues::Integer = 3;
    }

    satisfy aRecordThatUsedItsAttemptsIsStoppedForAPerson by toolchain;

    verification def test_a_record_that_used_its_attempts_is_stopped_for_a_person {
        subject tools : Toolchain;
        objective { verify aRecordThatUsedItsAttemptsIsStoppedForAPerson; }
    }
}
