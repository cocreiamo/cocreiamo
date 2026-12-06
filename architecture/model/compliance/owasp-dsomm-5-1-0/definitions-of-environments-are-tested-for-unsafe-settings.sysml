/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 2, activity 8fc3de67-7b8d-420b-8d24-f35928cfed6e, in the organization's words.
 *
 * Evidence: infrastructure: every-unit-with-resources-has-tests; shared: workflows-secure
 * Gap: No configuration scanner over the development container and the infrastructure code. Work: work/2026-12-04-scan-the-cloud-and-environment-configuration.md (open)
 */
package DsommDefinitionsOfEnvironmentsAreTestedForUnsafeSettings {
    private import Traceability::*;
    private import Structure::*;

    requirement definitionsOfEnvironmentsAreTestedForUnsafeSettings {
        doc /* The organization shall test the definitions of its environments, the development container and the infrastructure code, for unsafe settings. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "8fc3de67-7b8d-420b-8d24-f35928cfed6e"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The definitions are the development container and the infrastructure code; the tests of the infrastructure code check behaviour, not unsafe settings."; }
        subject organization : Organization;
    }

    verification def inspection_definitions_of_environments_are_tested_for_unsafe_settings {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify definitionsOfEnvironmentsAreTestedForUnsafeSettings; }
    }
}
