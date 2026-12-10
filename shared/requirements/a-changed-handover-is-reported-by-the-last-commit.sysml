package AChangedHandoverIsReportedByTheLastCommit {
    private import Shared::*;
    private import Traceability::*;

    requirement aChangedHandoverIsReportedByTheLastCommit {
        doc /* The apply workflow shall start an apply when the last commit
             * changed a handover, even when no plan changes. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::functional; rationale = "A credential handover that no plan shows would never reach the environments."; }
        subject tools : Toolchain;
    }

    satisfy aChangedHandoverIsReportedByTheLastCommit by toolchain;

    verification def test_a_changed_handover_is_reported_by_the_last_commit {
        subject tools : Toolchain;
        objective { verify aChangedHandoverIsReportedByTheLastCommit; }
    }
}
