package TheFilesACheckReadsAreTheTrackedAndUnignoredOnes {
    private import Shared::*;
    private import Traceability::*;

    requirement theFilesACheckReadsAreTheTrackedAndUnignoredOnes {
        doc /* A check shall read the files that git tracks or does not ignore,
             * and leave out shared, the vendored tree, a submodule and a
             * tracked file deleted from the working tree. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Every check must read the same set of files, or one of them passes on what another refuses."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theFilesACheckReadsAreTheTrackedAndUnignoredOnes by toolchain;

    verification def test_the_files_a_check_reads_are_the_tracked_and_unignored_ones {
        subject tools : Toolchain;
        objective { verify theFilesACheckReadsAreTheTrackedAndUnignoredOnes; }
    }

    verification def test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_vendored_tree {
        subject tools : Toolchain;
        objective { verify theFilesACheckReadsAreTheTrackedAndUnignoredOnes; }
    }

    verification def test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_deleted_file {
        subject tools : Toolchain;
        objective { verify theFilesACheckReadsAreTheTrackedAndUnignoredOnes; }
    }

    verification def test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_submodule {
        subject tools : Toolchain;
        objective { verify theFilesACheckReadsAreTheTrackedAndUnignoredOnes; }
    }

    verification def test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_relative_and_sorted {
        subject tools : Toolchain;
        objective { verify theFilesACheckReadsAreTheTrackedAndUnignoredOnes; }
    }

    verification def test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_not_a_repository {
        subject tools : Toolchain;
        objective { verify theFilesACheckReadsAreTheTrackedAndUnignoredOnes; }
    }
}
