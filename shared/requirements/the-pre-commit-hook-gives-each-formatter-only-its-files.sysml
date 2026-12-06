package ThePreCommitHookGivesEachFormatterOnlyItsFiles {
    private import Shared::*;
    private import Traceability::*;

    requirement thePreCommitHookGivesEachFormatterOnlyItsFiles {
        doc /* The pre-commit hook shall give each formatter only the staged
             * files of its kind, and fail when a formatter fails. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::functional; rationale = "A formatter given another kind of file, or a deleted one, fails or rewrites what it should not touch."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy thePreCommitHookGivesEachFormatterOnlyItsFiles by toolchain;

    verification def test_the_pre_commit_hook_gives_each_formatter_only_its_files {
        subject tools : Toolchain;
        objective { verify thePreCommitHookGivesEachFormatterOnlyItsFiles; }
    }

    verification def test_the_pre_commit_hook_gives_each_formatter_only_its_files_empty_index {
        subject tools : Toolchain;
        objective { verify thePreCommitHookGivesEachFormatterOnlyItsFiles; }
    }

    verification def test_the_pre_commit_hook_gives_each_formatter_only_its_files_deleted_file {
        subject tools : Toolchain;
        objective { verify thePreCommitHookGivesEachFormatterOnlyItsFiles; }
    }

    verification def test_the_pre_commit_hook_gives_each_formatter_only_its_files_formatter_fails {
        subject tools : Toolchain;
        objective { verify thePreCommitHookGivesEachFormatterOnlyItsFiles; }
    }
}
