package MeasuredPromotion {
    private import Traceability::*;
    private import Structure::*;

    requirement measuredPromotion {
        doc /* The organization shall measure, from end-of-task records kept as files, the lead time, the rework, the rejected verdicts, the defects that escaped after the merge and the token cost of each work item. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection_measured_promotion {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify measuredPromotion; }
    }
}
