package AutonomyByRiskClass {
    private import Traceability::*;
    private import Structure::*;

    requirement autonomyByRiskClass {
        doc /* An agent shall act alone only within the autonomy level of the risk class of its change; a class moves up only on measured results, and the founder approves in every case a change to a one-way door, to agent configuration or to a release. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__autonomy_by_risk_class {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify autonomyByRiskClass; }
    }
}
