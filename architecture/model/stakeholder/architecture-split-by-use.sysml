package ArchitectureSplitByUse {
    private import Traceability::*;
    private import Structure::*;

    requirement architectureSplitByUse {
        doc /* A file shall stay in the shared repository only if an agent working in another repository must read it; what is read to decide and to remember belongs in the public architecture repository, which holds no secret, no real tenant name and no personal name. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-architecture-is-split-by-use"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-architecture-is-split-by-use), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__architecture_split_by_use {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify architectureSplitByUse; }
    }
}
