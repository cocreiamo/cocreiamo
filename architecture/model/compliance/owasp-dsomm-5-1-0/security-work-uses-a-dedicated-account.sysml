/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 746025a6-dbfb-4087-a000-e46acab64ee1, in the organization's words.
 *
 * Evidence: architecture stakeholder: two-autonomous-identities; shared: assistant-identity-holds-no-administrator-power
 * Gap: No account is declared for security work. Work: work/2026-12-04-require-and-check-multi-factor-sign-in.md (open)
 */
package DsommSecurityWorkUsesADedicatedAccount {
    private import Traceability::*;
    private import Structure::*;

    requirement securityWorkUsesADedicatedAccount {
        doc /* The organization shall use a separate account for security activities. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "746025a6-dbfb-4087-a000-e46acab64ee1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The reviewer is a separate identity from the author; whether a further account for scans and findings is wanted is the founder's decision."; }
        subject organization : Organization;
    }

    verification def inspection_security_work_uses_a_dedicated_account {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityWorkUsesADedicatedAccount; }
    }
}
