package MeasuredPromotion {
    private import Traceability::*;
    private import Structure::*;

    requirement measuredPromotion {
        doc /* The organization shall measure, from end-of-task records kept as files, the lead time, the rework, the rejected verdicts, the defects that escaped after the merge and the token cost of each work item, and promote a risk class on those numbers. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__measured_promotion {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify measuredPromotion; }
    }
}
