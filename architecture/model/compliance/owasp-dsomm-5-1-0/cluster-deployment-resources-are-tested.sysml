/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 2, activity 621fb6a5-5c0a-4408-826a-068868bb031b, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommClusterDeploymentResourcesAreTested {
    private import Traceability::*;
    private import Structure::*;

    requirement clusterDeploymentResourcesAreTested {
        doc /* The organization shall test the deployment resources of its cluster for unsafe settings. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "621fb6a5-5c0a-4408-826a-068868bb031b"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The organization runs no cluster."; }
        subject organization : Organization;
    }

    verification def inspection_cluster_deployment_resources_are_tested {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify clusterDeploymentResourcesAreTested; }
    }
}
