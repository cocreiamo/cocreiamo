/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for applications / level 2, activity d918cd44-a972-43e9-a974-eff3f4a5dcfe, in the organization's words.
 *
 * Evidence: shared: artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, the-vulnerability-scan-fails-on-a-finding, every-install-reads-its-lock-file
 * Gap: None.
 */
package DsommServerSideComponentsAreScannedForKnownVulnerabilities {
    private import Traceability::*;
    private import Structure::*;

    requirement serverSideComponentsAreScannedForKnownVulnerabilities {
        doc /* The organization shall scan the server-side components it uses for known vulnerabilities. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "d918cd44-a972-43e9-a974-eff3f4a5dcfe"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The scan reads lock files, images and declared dependencies before the merge and on a schedule."; }
        subject organization : Organization;
    }

    verification def inspection_server_side_components_are_scanned_for_known_vulnerabilities {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify serverSideComponentsAreScannedForKnownVulnerabilities; }
    }
}
