/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Build / level 1, activity f6f7737f-25a9-4317-8de2-09bf59f29b5b, in the organization's words.
 *
 * Evidence: shared: every-check-runs-hermetically, builds-share-a-remote-cache-and-run-only-affected-targets, every-component-has-a-manifest-entry-and-a-build-target, verified-commit-promoted-without-human-step; infrastructure: same-command-everywhere
 * Gap: None.
 */
package DsommBuildIsADefinedAutomatedProcess {
    private import Traceability::*;
    private import Structure::*;

    requirement buildIsADefinedAutomatedProcess {
        doc /* The organization shall define its build, test, scan and release steps as code that runs the same way for every change. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "f6f7737f-25a9-4317-8de2-09bf59f29b5b"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "One entry point per moment runs the checks locally and in the pipeline."; }
        subject organization : Organization;
    }

    verification def inspection_build_is_a_defined_automated_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify buildIsADefinedAutomatedProcess; }
    }
}
