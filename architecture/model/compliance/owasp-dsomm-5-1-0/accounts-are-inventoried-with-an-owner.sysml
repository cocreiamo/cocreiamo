/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 2, activity 7fe91f4d-1228-46e3-84ca-47b1d1cb8e1b, in the organization's words.
 *
 * Evidence: infrastructure: github-apps-from-manifests, credentials-rotate
 * Gap: No generated inventory of accounts. Work: work/2026-12-04-inventories-and-a-decommissioning-process.md (open)
 */
package DsommAccountsAreInventoriedWithAnOwner {
    private import Traceability::*;
    private import Structure::*;

    requirement accountsAreInventoriedWithAnOwner {
        doc /* The organization shall keep an inventory of its human and machine accounts, each with an owner and a purpose. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "7fe91f4d-1228-46e3-84ca-47b1d1cb8e1b"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applications and tokens are declared as code; no inventory covers every account."; }
        subject organization : Organization;
    }

    verification def inspection_accounts_are_inventoried_with_an_owner {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify accountsAreInventoriedWithAnOwner; }
    }
}
