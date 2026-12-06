/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 1, activity 82e499d1-f463-4a4b-be90-68812a874af6, in the organization's words.
 *
 * Evidence: infrastructure: state-store-not-public, no-stored-credential-for-federated-platform; services/build-cache: token-required; services/status: only-default-branch-configures
 * Gap: None.
 */
package DsommEveryInternalSystemRequiresAuthentication {
    private import Traceability::*;
    private import Structure::*;

    requirement everyInternalSystemRequiresAuthentication {
        doc /* The organization shall require authentication to every internal system. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "82e499d1-f463-4a4b-be90-68812a874af6"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platforms, the state store, the key service and the services that write are all behind a sign-in or a signed token."; }
        subject organization : Organization;
    }

    verification def inspection_every_internal_system_requires_authentication {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify everyInternalSystemRequiresAuthentication; }
    }
}
