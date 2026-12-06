/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 1, activity 8098e416-e1ed-4ae4-a561-83efbe76bf57, in the organization's words.
 *
 * Evidence: infrastructure: nothing-by-hand-undeclared
 * Gap: The setting is declared but no requirement states it for every platform and no check reads it. Work: work/2026-12-04-require-and-check-multi-factor-sign-in.md (open)
 */
package DsommPrivilegedAccountsUseMoreThanOneFactor {
    private import Traceability::*;
    private import Structure::*;

    requirement privilegedAccountsUseMoreThanOneFactor {
        doc /* The organization shall require two or more factors for every privileged account of a system or application. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "8098e416-e1ed-4ae4-a561-83efbe76bf57"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The organization of GitHub requires two-factor sign-in, recorded in the register of what is set by hand."; }
        subject organization : Organization;
    }

    verification def inspection_privileged_accounts_use_more_than_one_factor {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify privilegedAccountsUseMoreThanOneFactor; }
    }
}
