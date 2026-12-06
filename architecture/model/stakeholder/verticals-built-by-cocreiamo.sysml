package VerticalsBuiltByCocreiamo {
    private import Traceability::*;
    private import Structure::*;

    requirement verticalsBuiltByCocreiamo {
        doc /* Every vertical shall be built by the company, alone or in collaboration with others, with no partner or agency owning a tenant. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-verticals-are-built-by-cocreiamo-in-collaboration-with-others"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-verticals-are-built-by-cocreiamo-in-collaboration-with-others), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__verticals_built_by_cocreiamo {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify verticalsBuiltByCocreiamo; }
    }
}
