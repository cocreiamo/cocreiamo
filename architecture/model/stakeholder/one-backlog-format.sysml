package OneBacklogFormat {
    private import Traceability::*;
    private import Structure::*;

    requirement oneBacklogFormat {
        doc /* Every repository shall keep its backlog in one format, the work record under work/, and keep no duplicate of its skills. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-simplification-of-the-agent-system), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__one_backlog_format {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify oneBacklogFormat; }
    }
}
