/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Application Hardening / level 2, activity a86c1fbc-28fd-4610-89a3-a7f73acfe45f, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommContainersRunAsANonRootUser {
    private import Traceability::*;
    private import Structure::*;

    requirement containersRunAsANonRootUser {
        doc /* The organization shall run every container of its own as a user that is not root. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "a86c1fbc-28fd-4610-89a3-a7f73acfe45f"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "No container of the organization runs in production; the platform runs Workers, and the product that ships images is frozen."; }
        subject organization : Organization;
    }

    verification def inspection_containers_run_as_a_non_root_user {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify containersRunAsANonRootUser; }
    }
}
