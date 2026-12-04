package BuildsShareARemoteCacheAndRunOnlyAffectedTargets {
    private import Shared::*;
    private import Traceability::*;

    requirement buildsShareARemoteCacheAndRunOnlyAffectedTargets {
        doc /* A hosted build shall read and write a remote cache of the organization, and a
             * pull request builds and tests only the targets its change can affect. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "Hosted runs stay fast as the monorepo grows."; }
        subject tools : Toolchain;
    }

    satisfy buildsShareARemoteCacheAndRunOnlyAffectedTargets by toolchain;

    verification def test_builds_share_a_remote_cache_and_run_only_affected_targets {
        subject tools : Toolchain;
        objective { verify buildsShareARemoteCacheAndRunOnlyAffectedTargets; }
    }

    verification def test_the_comparison_is_made_once_for_components_and_tests {
        subject tools : Toolchain;
        objective { verify buildsShareARemoteCacheAndRunOnlyAffectedTargets; }
    }
}
