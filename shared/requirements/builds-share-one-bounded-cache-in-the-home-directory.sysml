package BuildsShareOneBoundedCacheInTheHomeDirectory {
    private import Shared::*;
    private import Traceability::*;

    requirement buildsShareOneBoundedCacheInTheHomeDirectory {
        doc /* Every worktree shall build with one repository cache and one
             * disk cache under the home directory, by paths that name no user,
             * and the disk cache has a maximum size and a maximum age that the
             * Bazel version of the repository accepts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Each worktree has its own output base; only shared and bounded caches keep forty of them from storing every artefact forty times."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy buildsShareOneBoundedCacheInTheHomeDirectory by toolchain;

    verification def test_builds_share_one_bounded_cache_in_the_home_directory {
        subject tools : Toolchain;
        objective { verify buildsShareOneBoundedCacheInTheHomeDirectory; }
    }
}
