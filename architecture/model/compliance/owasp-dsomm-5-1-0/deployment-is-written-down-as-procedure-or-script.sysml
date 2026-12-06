/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 1, activity 74938a3f-1269-49b9-9d0f-c43a79a1985a, in the organization's words.
 *
 * Evidence: infrastructure: procedures-written, apply-only-from-main-after-approval; shared: every-component-has-the-deploy-workflow-the-deploy-task-starts
 * Gap: None.
 */
package DsommDeploymentIsWrittenDownAsProcedureOrScript {
    private import Traceability::*;
    private import Structure::*;

    requirement deploymentIsWrittenDownAsProcedureOrScript {
        doc /* The organization shall describe each deployment as a written procedure or as an executable script. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "74938a3f-1269-49b9-9d0f-c43a79a1985a"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Deployments are workflows and tasks, and the manual procedures are written."; }
        subject organization : Organization;
    }

    verification def inspection_deployment_is_written_down_as_procedure_or_script {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify deploymentIsWrittenDownAsProcedureOrScript; }
    }
}
