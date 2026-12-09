/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Build / level 2, activity a340f46b-6360-4cb8-847b-a0d3483d09d3, in the organization's words.
 *
 * Evidence: shared: workflows-run-on-standard-hosted-runners, every-runner-image-is-named-by-version, hosted-runs-restrict-outbound-traffic
 * Gap: None.
 */
package DsommBuildAndTestStepsRunInDisposableEnvironments {
    private import Traceability::*;
    private import Structure::*;

    requirement buildAndTestStepsRunInDisposableEnvironments {
        doc /* The organization shall run every build and test step in an environment that is created for the run and discarded afterwards. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "a340f46b-6360-4cb8-847b-a0d3483d09d3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Every job runs on a standard hosted runner that is new for each run."; }
        subject organization : Organization;
    }

    verification def inspection_build_and_test_steps_run_in_disposable_environments {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify buildAndTestStepsRunInDisposableEnvironments; }
    }
}
