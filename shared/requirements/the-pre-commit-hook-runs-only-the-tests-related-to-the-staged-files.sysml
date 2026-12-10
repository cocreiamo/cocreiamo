package ThePreCommitHookRunsOnlyTheTestsRelatedToTheStagedFiles {
    private import Shared::*;
    private import Traceability::*;

    requirement thePreCommitHookRunsOnlyTheTestsRelatedToTheStagedFiles {
        doc /* The pre-commit hook shall check the format and the lint of the staged files and run only the tests related to them, never the whole check, which belongs to CI. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::functional; rationale = "A heavy check at each commit exhausts the shared workstation and is bypassed by the agents it slows."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy thePreCommitHookRunsOnlyTheTestsRelatedToTheStagedFiles by toolchain;

    verification def test_the_pre_commit_hook_runs_only_the_tests_related_to_the_staged_files {
        subject tools : Toolchain;
        objective { verify thePreCommitHookRunsOnlyTheTestsRelatedToTheStagedFiles; }
    }
}
