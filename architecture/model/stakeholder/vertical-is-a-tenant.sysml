package VerticalIsATenant {
    private import Traceability::*;
    private import Structure::*;

    requirement verticalIsATenant {
        doc /* Each vertical shall be a business line of the company, not a separate company, and one tenant of the platform. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-verticals-are-business-lines-each-an-organization"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-verticals-are-business-lines-each-an-organization), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__vertical_is_a_tenant {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify verticalIsATenant; }
    }
}
