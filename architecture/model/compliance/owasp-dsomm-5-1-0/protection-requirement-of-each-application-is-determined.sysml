/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Process / level 2, activity 72737130-472c-4984-80f8-9ab2f1c2ed5d, in the organization's words.
 *
 * Evidence: architecture stakeholder: secret-only-if-it-fails-when-known
 * Gap: The security requirements of the Workers and sites are not written. Work: work/2026-12-04-write-the-security-case-and-the-test-policy.md (open)
 */
package DsommProtectionRequirementOfEachApplicationIsDetermined {
    private import Traceability::*;
    private import Structure::*;

    requirement protectionRequirementOfEachApplicationIsDetermined {
        doc /* The organization shall determine the protection requirement of each application from the criticality of its data, its exposure and its regulatory duties. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "72737130-472c-4984-80f8-9ab2f1c2ed5d"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The product is frozen; for the Workers, the sites and the pipeline the requirement is not yet written down."; }
        subject organization : Organization;
    }

    verification def inspection_protection_requirement_of_each_application_is_determined {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify protectionRequirementOfEachApplicationIsDetermined; }
    }
}
