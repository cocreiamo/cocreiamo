/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 2, activity 46d6a2a8-f9dc-4c15-9fc8-1723cfecbddc, in the organization's words.
 *
 * Evidence: infrastructure: drift-reported
 * Gap: No configuration scanner runs over the infrastructure. Work: work/2026-12-04-scan-the-cloud-and-environment-configuration.md (open)
 */
package DsommCloudConfigurationIsTestedByATool {
    private import Traceability::*;
    private import Structure::*;

    requirement cloudConfigurationIsTestedByATool {
        doc /* The organization shall test the configuration of its cloud accounts with a tool. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "46d6a2a8-f9dc-4c15-9fc8-1723cfecbddc"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Same case as the test of the configuration of the cloud environments, read once for both."; }
        subject organization : Organization;
    }

    verification def validateCloudConfigurationIsTestedByATool {
        subject organization : Organization;
        objective { verify cloudConfigurationIsTestedByATool; }
    }
}
