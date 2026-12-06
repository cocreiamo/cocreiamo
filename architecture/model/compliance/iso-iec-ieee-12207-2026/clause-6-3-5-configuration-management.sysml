/* ISO/IEC/IEEE 12207:2026, clause 6.3.5, in the organization's words.
 *
 * Evidence: rulesets and merge queue (infrastructure); decisions github-native-merge-queue-is-the-default, a-release-is-merged-only-when-the-founder-says, a-version-is-published-only-from-an-approved-release-pull-request, nothing-is-trusted-on-a-tag-a-branch-can-write; requirements generated-files-equal-the-generators-output, installed-adapters-match-their-source, work-index-equals-generator-output; mise.lock; the publish repository.
 * Gap: Configuration audits (e) are drift checks in infrastructure only; CODEOWNERS approval is not enforced (inventory DG-03). Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause635 {
    private import Traceability::*;
    private import Structure::*;

    requirement configurationManagement {
        doc /* The organization shall identify what is under configuration control, control the changes to it, record its status and audit it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.5"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.5 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Everything is in git. Main is protected by the ruleset of main, which the pull request in work/2026-12-04-protect-the-main-branch-of-the-public-monorepo.md applies; until it is applied the protection is not in force."; }
        subject organization : Organization;
    }

    verification def inspection_configuration_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify configurationManagement; }
    }
}
