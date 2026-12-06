package StagedFileOverDeclaredSizeIsRefused {
    private import Shared::*;
    private import Traceability::*;

    requirement stagedFileOverDeclaredSizeIsRefused {
        doc /* The pre-commit hook shall refuse a staged file larger than the
             * declared size that is not on an allowlist, with one line that
             * says to move it to the ignored cache. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-baseline-checks-of-every-repository"; }
        @Characteristics { type = RequirementType::quality; rationale = "A large file committed once stays in history for ever."; }
        subject tools : Toolchain;
    }

    satisfy stagedFileOverDeclaredSizeIsRefused by toolchain;

    verification def test_staged_file_over_declared_size_is_refused {
        subject tools : Toolchain;
        objective { verify stagedFileOverDeclaredSizeIsRefused; }
    }
}
