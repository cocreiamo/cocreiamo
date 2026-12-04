package CleanRemovesOnlyTheCaches {
    private import Shared::*;
    private import Traceability::*;

    requirement cleanRemovesOnlyTheCaches {
        doc /* The clean task shall remove the caches and never a tracked file
             * or another tree. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A clean that removes a tracked file destroys the work it was asked to tidy."; }
        subject tools : Toolchain;
    }

    satisfy cleanRemovesOnlyTheCaches by toolchain;

    verification def test_clean_removes_only_the_caches {
        subject tools : Toolchain;
        objective { verify cleanRemovesOnlyTheCaches; }
    }

    verification def test_clean_removes_only_the_caches_tracked_file_inside {
        subject tools : Toolchain;
        objective { verify cleanRemovesOnlyTheCaches; }
    }
}
