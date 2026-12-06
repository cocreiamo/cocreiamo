/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for applications / level 2, activity 65a2d7d9-5441-46bf-a4e3-f76919857750, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommDynamicScanCoversEveryRoleOfTheService {
    private import Traceability::*;
    private import Structure::*;

    requirement dynamicScanCoversEveryRoleOfTheService {
        doc /* The organization shall run the dynamic scan signed in as each role that the service has. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "65a2d7d9-5441-46bf-a4e3-f76919857750"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The services have no user roles: the sites are public and the writing services know a job token only."; }
        subject organization : Organization;
    }

    verification def inspection_dynamic_scan_covers_every_role_of_the_service {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify dynamicScanCoversEveryRoleOfTheService; }
    }
}
