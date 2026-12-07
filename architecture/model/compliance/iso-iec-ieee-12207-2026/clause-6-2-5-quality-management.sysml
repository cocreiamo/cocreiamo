/* ISO/IEC/IEEE 12207:2026, clause 6.2.5, in the organization's words.
 *
 * Evidence: decisions baseline-checks-of-every-repository, fitness-functions-are-architectural, running-tests-standard; requirements every-check-seen-to-fail, spelling-checked, code-linted, text-files-formatted, recurrences-are-counted-per-class, learnings-not-stale; the measures of the way of working (mise run metrics:report) read at the quarterly review.
 * Gap: The analysis of results (d) and the improvement drawn from them (e) are read at the quarterly review from the generated measures; the first review has not been held; a scheduled job prepares each month's review (requirement theMonthlyReviewIsPreparedByAScheduledJob, workflow review.yml, disabled until its credentials are entered). Work: work/2026-12-03-process-and-risk-review-cycle.md (open)
 */
package Iso12207Clause625 {
    private import Traceability::*;
    private import Structure::*;

    requirement qualityManagement {
        doc /* The organization shall have a quality policy, set quality goals, check quality, and analyse the results to improve. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.2.5"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.2.5 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The baseline checks and the policy of quality are the quality management of the organization."; }
        subject organization : Organization;
    }

    verification def inspection_quality_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify qualityManagement; }
    }
}
