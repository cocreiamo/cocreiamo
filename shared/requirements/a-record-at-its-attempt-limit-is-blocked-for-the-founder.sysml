package ARecordAtItsAttemptLimitIsBlockedForTheFounder {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordAtItsAttemptLimitIsBlockedForTheFounder {
        doc /* The dispatcher shall count every start of a record toward its
             * attempt limit, whatever the cause, and at the limit block the
             * record and return it to the founder with the last error seen. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame UnstoppableAgent::unstoppableAgent;
        frame VendorOutage::vendorOutage;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A record that fails again and again, for whatever cause, spends the budget without end and must come to the founder."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Starting figure approved by the founder on 2026-12-06 (decision A10), kept in one file and revised on measurements after two weeks; no measurement and no other evidence yet. A start is any start of a run of the record: planning, author, fixer or judge.
        attribute maxAttemptsPerRecord : ScalarValues::Integer = 3;
    }

    satisfy aRecordAtItsAttemptLimitIsBlockedForTheFounder by toolchain;

    verification def test_a_record_at_its_attempt_limit_is_blocked_for_the_founder {
        subject tools : Toolchain;
        objective { verify aRecordAtItsAttemptLimitIsBlockedForTheFounder; }
    }
}
