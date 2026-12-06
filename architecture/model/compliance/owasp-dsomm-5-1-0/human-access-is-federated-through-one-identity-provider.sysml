/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 2, activity 6ffb2c07-8fca-4bc1-a219-1d1944a3bbac, in the organization's words.
 *
 * Evidence: infrastructure: no-stored-credential-for-federated-platform
 * Gap: The founder decides which provider is the one and lists the local accounts. Work: work/2026-12-04-require-and-check-multi-factor-sign-in.md (open)
 */
package DsommHumanAccessIsFederatedThroughOneIdentityProvider {
    private import Traceability::*;
    private import Structure::*;

    requirement humanAccessIsFederatedThroughOneIdentityProvider {
        doc /* The organization shall federate human access to its systems through one identity provider and keep local accounts as inventoried exceptions. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "6ffb2c07-8fca-4bc1-a219-1d1944a3bbac"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "One person signs in to a few platforms; the question is which provider is the single one."; }
        subject organization : Organization;
    }

    verification def inspection_human_access_is_federated_through_one_identity_provider {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify humanAccessIsFederatedThroughOneIdentityProvider; }
    }
}
