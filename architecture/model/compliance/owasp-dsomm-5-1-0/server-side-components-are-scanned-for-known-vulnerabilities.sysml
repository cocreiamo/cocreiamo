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
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The scan reads lock files, images and declared dependencies before the merge and on a schedule."; }
        subject organization : Organization;
    }

    verification def validateServerSideComponentsAreScannedForKnownVulnerabilities {
        subject organization : Organization;
        objective { verify serverSideComponentsAreScannedForKnownVulnerabilities; }
    }
}
