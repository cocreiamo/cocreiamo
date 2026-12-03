package ReleaseOnlyFromApprovedPullRequest {
    private import Traceability::*;
    private import Structure::*;

    requirement releaseOnlyFromApprovedPullRequest {
        doc /* A version shall be published only from the merge of an approved
             * release pull request, the promotion of a verified
             * commit to candidate and to the green branch shall
             * stay automatic, and the gate that enforces this
             * shall belong to the owner of the release resources. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-version-is-published-only-from-an-approved-release-pull-request"; }
        subject organization : Organization;
    }

    verification def validate_release_only_from_approved_pull_request {
        subject organization : Organization;
        objective { verify releaseOnlyFromApprovedPullRequest; }
    }
}
