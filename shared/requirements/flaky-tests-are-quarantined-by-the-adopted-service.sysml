package FlakyTestsAreQuarantinedByTheAdoptedService {
    private import Shared::*;
    private import Traceability::*;

    requirement flakyTestsAreQuarantinedByTheAdoptedService {
        doc /* Every job that only runs tests shall write their results as JUnit and upload them to the adopted flaky-test service with an action pinned by commit and its tools pinned by version, and shall pass after a failed run only when the service answers that every failed test is in quarantine. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-the-queue-never-stalls"; }
        @Characteristics { type = RequirementType::functional; rationale = "A flaky test that ejects a group of the merge queue stops every change behind it."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy flakyTestsAreQuarantinedByTheAdoptedService by toolchain;

    verification def test_flaky_tests_are_quarantined_by_the_adopted_service {
        subject tools : Toolchain;
        objective { verify flakyTestsAreQuarantinedByTheAdoptedService; }
    }
}
