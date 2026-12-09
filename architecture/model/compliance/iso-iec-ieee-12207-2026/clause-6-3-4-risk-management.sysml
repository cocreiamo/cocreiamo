/* ISO/IEC/IEEE 12207:2026, clause 6.3.4, in the organization's words.
 *
 * Evidence: risks/ (register, review cycle and seven records in the form of the organization); decision 2026-12-03-the-founder-works-alone-as-a-freelancer; infrastructure ADR 0006 (accepted risk); skill one-way-doors.
 * Gap: Impact and likelihood of the seven risks are confirmed by the founder; the first review of the cycle has not been held; a scheduled job prepares each month's review (requirement theMonthlyReviewIsPreparedByAScheduledJob, workflow review.yml, disabled until its credentials are entered). Work: work/2026-12-03-process-and-risk-review-cycle.md (open)
 */
package Iso12207Clause634 {
    private import Traceability::*;
    private import Structure::*;

    requirement riskManagement {
        doc /* The organization shall identify its risks, analyse them, treat them, monitor them and keep the profile of its risks. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.4 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The risks threaten the continuity of one person's company and the platform."; }
        subject organization : Organization;
    }

    verification def inspection_risk_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify riskManagement; }
    }
}
