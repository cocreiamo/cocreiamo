package ARerunOfAFailedTestGathersEvidenceAndNeverClosesTheTriage {
    private import Shared::*;
    private import Traceability::*;

    requirement aRerunOfAFailedTestGathersEvidenceAndNeverClosesTheTriage {
        doc /* A rerun of a failed test shall gather evidence for its classification and never be the closing line of the triage. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-test-health-register-triage-and-sheriff"; }
        @Characteristics { type = RequirementType::quality; rationale = "A second attempt that passes hides a flaky test instead of registering it."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aRerunOfAFailedTestGathersEvidenceAndNeverClosesTheTriage by toolchain;

    verification def test_a_rerun_of_a_failed_test_gathers_evidence_and_never_closes_the_triage {
        subject tools : Toolchain;
        objective { verify aRerunOfAFailedTestGathersEvidenceAndNeverClosesTheTriage; }
    }
}
