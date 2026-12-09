/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Application Hardening / level 1, activity b597928e-54d6-48a5-a806-8003dcd56aab, in the organization's words.
 *
 * Evidence: services/sites: every-response-carries-security-headers; services/build-cache: token-required, token-signed-by-hosting-platform
 * Gap: The mapping of the standard to the Workers and the sites is not done. Work: work/2026-12-04-harden-and-probe-the-workers-and-the-sites.md (open)
 */
package DsommApplicationsMeetHalfOfTheVerificationStandardLevelOne {
    private import Traceability::*;
    private import Structure::*;

    requirement applicationsMeetHalfOfTheVerificationStandardLevelOne {
        doc /* The organization shall check its applications against the first level of the application security verification standard and meet at least half of its items. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "b597928e-54d6-48a5-a806-8003dcd56aab"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The Workers and the sites are the applications; no item-by-item check against the standard exists."; }
        subject organization : Organization;
    }

    verification def inspection_applications_meet_half_of_the_verification_standard_level_one {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify applicationsMeetHalfOfTheVerificationStandardLevelOne; }
    }
}
