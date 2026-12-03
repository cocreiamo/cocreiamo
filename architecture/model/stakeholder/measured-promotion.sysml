package MeasuredPromotion {
    private import Traceability::*;
    private import Structure::*;

    requirement measuredPromotion {
        doc /* The organization shall measure, from end-of-task records kept as
             * files, the lead time, the rework, the rejected
             * verdicts, the defects that escaped after the merge
             * and the token cost of each work item, and shall
             * promote a risk class on those numbers. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        subject organization : Organization;
    }

    verification def validate_measured_promotion {
        subject organization : Organization;
        objective { verify measuredPromotion; }
    }
}
