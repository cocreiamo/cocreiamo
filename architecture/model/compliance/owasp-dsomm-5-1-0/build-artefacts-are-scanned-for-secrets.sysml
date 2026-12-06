/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 1, activity d5e6303c-d5c6-4d59-b258-a3b9de38a07f, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: No secret scan of the built bundles. Work: work/2026-12-04-scan-the-cloud-and-environment-configuration.md (open)
 */
package DsommBuildArtefactsAreScannedForSecrets {
    private import Traceability::*;
    private import Structure::*;

    requirement buildArtefactsAreScannedForSecrets {
        doc /* The organization shall scan the artefacts it builds, images and bundles, for stored secrets. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "d5e6303c-d5c6-4d59-b258-a3b9de38a07f"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The scan reads the source, not the bundle a Worker is deployed from."; }
        subject organization : Organization;
    }

    verification def inspection_build_artefacts_are_scanned_for_secrets {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify buildArtefactsAreScannedForSecrets; }
    }
}
