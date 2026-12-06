/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for applications / level 2, activity 07796811-37f9-467c-9ff2-48f346e77ff3, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: No dynamic scan exists. Work: work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md (open)
 */
package DsommASimpleDynamicScanGivesABaseline {
    private import Traceability::*;
    private import Structure::*;

    requirement aSimpleDynamicScanGivesABaseline {
        doc /* The organization shall run a simple dynamic scan of each web application to get a baseline, in the build when it takes under ten minutes. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "07796811-37f9-467c-9ff2-48f346e77ff3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The sites and the status page are web applications."; }
        subject organization : Organization;
    }

    verification def inspection_a_simple_dynamic_scan_gives_a_baseline {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aSimpleDynamicScanGivesABaseline; }
    }
}
