/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 2, activity 598e9f13-1ac8-4a01-b85e-8fab93ee81de, in the organization's words.
 *
 * Evidence: infrastructure: nothing-by-hand-undeclared
 * Gap: Same as the privileged accounts: declared by hand, not stated or checked per platform. Work: work/2026-12-04-require-and-check-multi-factor-sign-in.md (open)
 */
package DsommEveryAccountUsesMoreThanOneFactor {
    private import Traceability::*;
    private import Structure::*;

    requirement everyAccountUsesMoreThanOneFactor {
        doc /* The organization shall require two or more factors for every account on every important system. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "598e9f13-1ac8-4a01-b85e-8fab93ee81de"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Extends the privileged accounts to all of them."; }
        subject organization : Organization;
    }

    verification def inspection_every_account_uses_more_than_one_factor {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify everyAccountUsesMoreThanOneFactor; }
    }
}
