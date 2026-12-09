/* ISO/IEC/IEEE 12207:2026, clause 6.3.2, in the organization's words.
 *
 * Evidence: skills judging-a-lot, reporting-to-the-leader; requirements review-report-per-promotion, verdict-set-on-the-full-head-sha, lots-status-lists-failing-checks, lots-ready-not-merged-within-limit; decision autonomy-levels-by-risk-class-replace-standing-autonomies; the generated measures and their series.
 * Gap: The performance measures (a) are generated and appended weekly; the analysis of deviations (d) is the quarterly review (risks/README.md), whose first review has not been held; a scheduled job prepares each month's review (requirement theMonthlyReviewIsPreparedByAScheduledJob, workflow review.yml, disabled until its credentials are entered). Work: work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md (done); work/2026-12-03-process-and-risk-review-cycle.md (open)
 */
package Iso12207Clause632 {
    private import Traceability::*;
    private import Structure::*;

    requirement projectAssessmentAndControl {
        doc /* The organization shall measure the progress of each project against its plan, find deviations, and act on them. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.2 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The judge, the status of the lots and the founder's gates assess and control the work."; }
        subject organization : Organization;
    }

    verification def inspection_project_assessment_and_control {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify projectAssessmentAndControl; }
    }
}
