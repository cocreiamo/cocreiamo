package VersionPublishedOnlyFromApprovedReleaseMerge {
    private import Shared::*;
    private import Traceability::*;

    requirement versionPublishedOnlyFromApprovedReleaseMerge {
        doc /* The release gate shall publish a version only from the merge
             * of an approved release pull request, and it belongs to the
             * owner of the release resources, not to the product. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-version-is-published-only-from-an-approved-release-pull-request"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Publishing is a one-way door that needs an approved release."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject gate : ReleaseGate;
    }

    satisfy versionPublishedOnlyFromApprovedReleaseMerge by gate;

    verification def test_version_published_only_from_approved_release_merge {
        subject tools : Toolchain;
        objective { verify versionPublishedOnlyFromApprovedReleaseMerge; }
    }
}
