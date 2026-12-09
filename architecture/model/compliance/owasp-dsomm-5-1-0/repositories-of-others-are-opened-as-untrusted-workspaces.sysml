/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Isolation / level 2, activity 859c71b6-110f-40a9-9c98-20e8314ebdb7, in the organization's words.
 *
 * Evidence: shared: agent-jobs-never-check-out-pull-request-code, third-party-changes-touch-no-folder, workflows-never-run-on-pull-request-target
 * Gap: No rule forbids a session on the workstation from honouring the hooks and settings of a repository of unknown origin. Work: work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommRepositoriesOfOthersAreOpenedAsUntrustedWorkspaces {
    private import Traceability::*;
    private import Structure::*;

    requirement repositoriesOfOthersAreOpenedAsUntrustedWorkspaces {
        doc /* The organization shall open a repository of third parties only in isolation, without the agent settings that the repository carries. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "859c71b6-110f-40a9-9c98-20e8314ebdb7"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The monorepo takes in third-party code as snapshots and agent jobs never read a pull request's code."; }
        subject organization : Organization;
    }

    verification def inspection_repositories_of_others_are_opened_as_untrusted_workspaces {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify repositoriesOfOthersAreOpenedAsUntrustedWorkspaces; }
    }
}
