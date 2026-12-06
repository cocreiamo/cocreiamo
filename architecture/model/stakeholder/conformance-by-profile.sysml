package ConformanceByProfile {
    private import Traceability::*;
    private import Structure::*;

    requirement conformanceByProfile {
        doc /* The organization shall state conformance to a standard once, as the requirements of its applicable clauses with their applicability, citing clause numbers and never text, and create no skill for a standard. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-conformance-lives-in-compliance-profiles"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-conformance-lives-in-compliance-profiles), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__conformance_by_profile {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify conformanceByProfile; }
    }
}
