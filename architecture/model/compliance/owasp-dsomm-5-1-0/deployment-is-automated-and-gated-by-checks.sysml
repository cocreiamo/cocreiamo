/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 1, activity 67e1a9aa-9fbf-4ec5-a2de-400f01960c51, in the organization's words.
 *
 * Evidence: shared: verified-commit-promoted-without-human-step, a-worker-is-deployed-only-after-its-tests, release-comes-only-from-the-green-of-its-component, rollback-restores-the-previous-digest; infrastructure: the-pipeline-approves-only-when-everything-holds
 * Gap: None.
 */
package DsommDeploymentIsAutomatedAndGatedByChecks {
    private import Traceability::*;
    private import Structure::*;

    requirement deploymentIsAutomatedAndGatedByChecks {
        doc /* The organization shall deploy by an automated pipeline that deploys only what its checks have passed. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "67e1a9aa-9fbf-4ec5-a2de-400f01960c51"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "A Worker deploys after its tests and a verified commit is promoted without a human step."; }
        subject organization : Organization;
    }

    verification def inspection_deployment_is_automated_and_gated_by_checks {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify deploymentIsAutomatedAndGatedByChecks; }
    }
}
