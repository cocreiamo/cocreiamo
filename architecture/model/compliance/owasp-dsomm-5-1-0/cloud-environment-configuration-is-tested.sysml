/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for infrastructure / level 2, activity 7bb70764-9392-4462-935d-e55b2e148199, in the organization's words.
 *
 * Evidence: infrastructure: drift-reported, every-change-planned
 * Gap: No configuration scanner runs over the infrastructure. Work: work/2026-12-04-scan-the-cloud-and-environment-configuration.md (open)
 */
package DsommCloudEnvironmentConfigurationIsTested {
    private import Traceability::*;
    private import Structure::*;

    requirement cloudEnvironmentConfigurationIsTested {
        doc /* The organization shall test the configuration of its cloud environments with a tool. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "7bb70764-9392-4462-935d-e55b2e148199"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The cloud resources are code, compared daily against the real ones; no tool tests them against a baseline."; }
        subject organization : Organization;
    }

    verification def validateCloudEnvironmentConfigurationIsTested {
        subject organization : Organization;
        objective { verify cloudEnvironmentConfigurationIsTested; }
    }
}
