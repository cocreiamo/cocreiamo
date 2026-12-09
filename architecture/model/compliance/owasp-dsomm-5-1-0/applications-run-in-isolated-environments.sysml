/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 3a94d55e-fd82-4996-9eb3-20d23ff2a873, in the organization's words.
 *
 * Evidence: shared: every-component-has-the-deploy-workflow-the-deploy-task-starts, components-are-versioned-independently
 * Gap: None.
 */
package DsommApplicationsRunInIsolatedEnvironments {
    private import Traceability::*;
    private import Structure::*;

    requirement applicationsRunInIsolatedEnvironments {
        doc /* The organization shall run each application in its own isolated environment. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "3a94d55e-fd82-4996-9eb3-20d23ff2a873"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Each service is a Worker deployed on its own, with its own bindings, on isolates of the provider; containers are not used."; }
        subject organization : Organization;
    }

    verification def inspection_applications_run_in_isolated_environments {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify applicationsRunInIsolatedEnvironments; }
    }
}
