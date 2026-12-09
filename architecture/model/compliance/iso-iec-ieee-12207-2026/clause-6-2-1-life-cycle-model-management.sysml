/* ISO/IEC/IEEE 12207:2026, clause 6.2.1, in the organization's words.
 *
 * Evidence: strategy/operating-model.md; decisions the-flow-of-a-lot-is-written-once, simplification-of-the-agent-system, autonomy-levels-by-risk-class-replace-standing-autonomies; skills running-a-lot, composing-agents, one-way-doors, learning-cycle; requirement every-check-is-requirement; the quarterly review of the processes in risks/README.md.
 * Gap: The assessment of the models (d) is the learning cycle and the quarterly review of the processes, folded into the review of the risks; the first review has not been held; a scheduled job prepares each month's review (requirement theMonthlyReviewIsPreparedByAScheduledJob, workflow review.yml, disabled until its credentials are entered). Work: work/2026-12-03-process-and-risk-review-cycle.md (open)
 */
package Iso12207Clause621 {
    private import Traceability::*;
    private import Structure::*;

    requirement lifeCycleModelManagement {
        doc /* The organization shall define, maintain and assess the models of its life cycle processes, with the roles and the policies that govern them. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.2.1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.2.1 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The operating model is the life cycle model of the organization."; }
        subject organization : Organization;
    }

    verification def inspection_life_cycle_model_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify lifeCycleModelManagement; }
    }
}
