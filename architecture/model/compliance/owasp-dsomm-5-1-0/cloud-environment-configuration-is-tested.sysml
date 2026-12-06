/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for infrastructure / level 2, activity 7bb70764-9392-4462-935d-e55b2e148199, in the organization's words.
 *
 * Evidence: infrastructure: drift-reported, every-change-planned
 * Gap: No configuration scanner runs over the infrastructure. Work: work/2026-12-04-scan-the-cloud-and-environment-configuration.md (open)
 */
package DsommCloudEnvironmentConfigurationIsTested {
    private import Traceability::*;
    private import Structure::*;

    requirement cloudEnvironmentConfigurationIsTested {
        doc /* The organization shall test the configuration of its cloud environments with a tool that reads the configuration of the running environments. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "7bb70764-9392-4462-935d-e55b2e148199"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The cloud resources are code, compared daily against the real ones; no tool tests them against a baseline."; }
        subject organization : Organization;
    }

    verification def inspection_cloud_environment_configuration_is_tested {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify cloudEnvironmentConfigurationIsTested; }
    }
}
