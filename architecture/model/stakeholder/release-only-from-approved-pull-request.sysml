package ReleaseOnlyFromApprovedPullRequest {
    private import Traceability::*;
    private import Structure::*;

    requirement releaseOnlyFromApprovedPullRequest {
        doc /* The organization shall publish a version only from the merge of an approved release pull request; the promotion of a verified commit to candidate and to the green branch stays automatic, and the gate that enforces this belongs to the owner of the release resources. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-version-is-published-only-from-an-approved-release-pull-request"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-a-version-is-published-only-from-an-approved-release-pull-request), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__release_only_from_approved_pull_request {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify releaseOnlyFromApprovedPullRequest; }
    }
}
