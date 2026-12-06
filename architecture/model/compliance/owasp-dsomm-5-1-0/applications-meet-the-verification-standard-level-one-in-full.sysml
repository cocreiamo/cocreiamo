/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Application Hardening / level 2, activity cf819225-30cb-4702-8e32-60225eedc33d, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: Same gap as the half-level activity; the figure is read from the mapping. Work: work/2026-12-04-harden-and-probe-the-workers-and-the-sites.md (open)
 */
package DsommApplicationsMeetTheVerificationStandardLevelOneInFull {
    private import Traceability::*;
    private import Structure::*;

    requirement applicationsMeetTheVerificationStandardLevelOneInFull {
        doc /* The organization shall meet at least ninety-five percent of the items of the first level of the application security verification standard. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "cf819225-30cb-4702-8e32-60225eedc33d"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Follows the activity of half of the items; the same mapping gives the figure."; }
        subject organization : Organization;
    }

    verification def inspection_applications_meet_the_verification_standard_level_one_in_full {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify applicationsMeetTheVerificationStandardLevelOneInFull; }
    }
}
