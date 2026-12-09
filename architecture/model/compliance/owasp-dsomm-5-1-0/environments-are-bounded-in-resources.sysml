/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 760f1056-b0ee-4f22-a35b-f65446f944ca, in the organization's words.
 *
 * Evidence: shared: every-job-has-timeout, an-agent-starts-only-under-its-limits; infrastructure: hosted-jobs-within-budget
 * Gap: None.
 */
package DsommEnvironmentsAreBoundedInResources {
    private import Traceability::*;
    private import Structure::*;

    requirement environmentsAreBoundedInResources {
        doc /* The organization shall bound each environment in memory, processor time, disk and duration. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "760f1056-b0ee-4f22-a35b-f65446f944ca"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Jobs have a timeout and a budget of hosted jobs, agents have a memory limit, and Workers run under the limits of the provider."; }
        subject organization : Organization;
    }

    verification def inspection_environments_are_bounded_in_resources {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify environmentsAreBoundedInResources; }
    }
}
