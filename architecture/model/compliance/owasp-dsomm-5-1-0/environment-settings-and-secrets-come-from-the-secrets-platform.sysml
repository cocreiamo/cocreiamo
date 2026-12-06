/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 2, activity df428c9d-efa0-4226-9f47-a15bb53f822b, in the organization's words.
 *
 * Evidence: infrastructure: no-secret-in-clear-in-repository, a-secret-is-written-only-into-its-own-file, credentials-handed-over-by-the-pipeline; shared: the-secrets-reach-the-worker-through-a-private-file, an-empty-secret-stops-the-deploy-before-wrangler
 * Gap: None.
 */
package DsommEnvironmentSettingsAndSecretsComeFromTheSecretsPlatform {
    private import Traceability::*;
    private import Structure::*;

    requirement environmentSettingsAndSecretsComeFromTheSecretsPlatform {
        doc /* The organization shall hand secrets and settings that differ between environments to a deployment by the secret facilities of the platform, never in clear in the repository. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "df428c9d-efa0-4226-9f47-a15bb53f822b"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Secrets are encrypted with the key service and reach a Worker through a private file or the platform."; }
        subject organization : Organization;
    }

    verification def inspection_environment_settings_and_secrets_come_from_the_secrets_platform {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify environmentSettingsAndSecretsComeFromTheSecretsPlatform; }
    }
}
