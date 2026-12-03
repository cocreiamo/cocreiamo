package FounderDecidesDesign {
    private import Traceability::*;
    private import Structure::*;

    requirement founderDecidesDesign {
        doc /* The founder shall decide design and one-way doors on one
             * recommendation, and an agent shall close open work
             * and reach a clean checkpoint on the main branch
             * without waiting for them. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-founder-leads-as-senior-architect"; }
        subject organization : Organization;
    }

    verification def validate_founder_decides_design {
        subject organization : Organization;
        objective { verify founderDecidesDesign; }
    }
}
