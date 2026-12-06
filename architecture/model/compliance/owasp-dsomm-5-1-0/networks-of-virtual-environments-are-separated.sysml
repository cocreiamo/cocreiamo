/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 4ce24abd-8ba6-494c-828d-4d193e28e4a1, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommNetworksOfVirtualEnvironmentsAreSeparated {
    private import Traceability::*;
    private import Structure::*;

    requirement networksOfVirtualEnvironmentsAreSeparated {
        doc /* The organization shall control the communication between its virtual environments. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "4ce24abd-8ba6-494c-828d-4d193e28e4a1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "No virtual environments of the organization talk to each other; hosted runners are limited in the destinations they reach."; }
        subject organization : Organization;
    }

    verification def inspection_networks_of_virtual_environments_are_separated {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify networksOfVirtualEnvironmentsAreSeparated; }
    }
}
