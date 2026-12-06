/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for applications / level 2, activity 9711f871-f79d-4573-8d4f-d2c98fd0d18e, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: No dynamic scan exists. Work: work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md (open)
 */
package DsommDynamicContentOfBrowsersIsCoveredByTheDynamicScan {
    private import Traceability::*;
    private import Structure::*;

    requirement dynamicContentOfBrowsersIsCoveredByTheDynamicScan {
        doc /* The organization shall have the dynamic scan execute the scripts that run in a browser. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "9711f871-f79d-4573-8d4f-d2c98fd0d18e"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The public site and the status page run scripts in the browser."; }
        subject organization : Organization;
    }

    verification def inspection_dynamic_content_of_browsers_is_covered_by_the_dynamic_scan {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify dynamicContentOfBrowsersIsCoveredByTheDynamicScan; }
    }
}
