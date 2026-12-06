package FlakyTestsAreRegisteredWithOwnerEvidenceAndExpiry {
    private import Shared::*;
    private import Traceability::*;

    requirement flakyTestsAreRegisteredWithOwnerEvidenceAndExpiry {
        doc /* The owner of a test known to fail without a change of the
             * code shall keep it in a register of flaky tests, each entry
             * naming the test, the evidence, a work item that owns the
             * cause and the day the entry expires; the check fails on an
             * entry that has expired, that lives longer than the limit of
             * this requirement, whose work item does not exist or is
             * closed, or that is incomplete. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-test-health-register-triage-and-sheriff"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A flaky test needs an owner and an end, or it is ignored for ever."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // The most days an entry may be kept from the day it is registered: a quarantine
        // that cannot lapse is a test that is never fixed. 30 is the value chosen for now,
        // an unverified assumption to be corrected by the first entries.
        attribute maxDaysRegistered : ScalarValues::Integer = 30;
    }

    satisfy flakyTestsAreRegisteredWithOwnerEvidenceAndExpiry by toolchain;

    verification def test_flaky_tests_are_registered_with_owner_evidence_and_expiry {
        subject tools : Toolchain;
        objective { verify flakyTestsAreRegisteredWithOwnerEvidenceAndExpiry; }
    }
}
