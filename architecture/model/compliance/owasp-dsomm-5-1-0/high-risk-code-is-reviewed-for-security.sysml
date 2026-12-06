/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 2, activity 7121b0c7-6ace-4d6b-95d0-94535dbccb57, in the organization's words.
 *
 * Evidence: shared: only-the-reviewer-writes-the-verdict-and-the-findings-review, findings-carry-type-location-and-scenario, review-report-per-promotion
 * Gap: The reviewer role has no list of security-sensitive areas, and the second human reviewer is undecided. Work: work/2026-12-04-decide-on-a-second-reviewer-whose-approval-counts.md (open)
 */
package DsommHighRiskCodeIsReviewedForSecurity {
    private import Traceability::*;
    private import Structure::*;

    requirement highRiskCodeIsReviewedForSecurity {
        doc /* The organization shall have code in the high-risk areas of authentication, authorisation, parsing, cryptography and configuration reviewed for security by someone other than its author. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "7121b0c7-6ace-4d6b-95d0-94535dbccb57"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The reviewer is a separate identity from the author; whether a human second reviewer is needed is the founder's decision."; }
        subject organization : Organization;
    }

    verification def inspection_high_risk_code_is_reviewed_for_security {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify highRiskCodeIsReviewedForSecurity; }
    }
}
