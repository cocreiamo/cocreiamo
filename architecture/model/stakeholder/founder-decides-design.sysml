package FounderDecidesDesign {
    private import Traceability::*;
    private import Structure::*;

    requirement founderDecidesDesign {
        doc /* The founder shall decide design and one-way doors on one recommendation; an agent closes open work and reaches a clean checkpoint on the main branch without waiting for them. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-founder-leads-as-senior-architect"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-founder-leads-as-senior-architect), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__founder_decides_design {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify founderDecidesDesign; }
    }
}
