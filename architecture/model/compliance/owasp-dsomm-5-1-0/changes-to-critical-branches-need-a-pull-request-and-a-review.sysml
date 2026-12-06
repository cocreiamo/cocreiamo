/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Development and Source Control / level 2, activity e7598ac4-b082-4e56-b7df-e2c6b426a5e2, in the organization's words.
 *
 * Evidence: infrastructure: main-branch-protected; shared: required-checks-run-in-the-merge-queue-and-are-never-skipped, pushed-branch-is-never-rewritten
 * Gap: The monorepo has no ruleset or branch protection on its main branch (read on 2026-12-04). Work: work/2026-12-04-protect-the-main-branch-of-the-public-monorepo.md (open)
 */
package DsommChangesToCriticalBranchesNeedAPullRequestAndAReview {
    private import Traceability::*;
    private import Structure::*;

    requirement changesToCriticalBranchesNeedAPullRequestAndAReview {
        doc /* The organization shall let a critical branch change only through a pull request that passes review and checks. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "e7598ac4-b082-4e56-b7df-e2c6b426a5e2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The requirement exists for the infrastructure; the ruleset of the public monorepo is written but not in force."; }
        subject organization : Organization;
    }

    verification def inspection_changes_to_critical_branches_need_a_pull_request_and_a_review {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify changesToCriticalBranchesNeedAPullRequestAndAReview; }
    }
}
