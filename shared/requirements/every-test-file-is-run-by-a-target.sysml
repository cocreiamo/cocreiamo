package EveryTestFileIsRunByATarget {
    private import Shared::*;
    private import Traceability::*;

    requirement everyTestFileIsRunByATarget {
        doc /* The build file of the package that holds a test file under a tests
             * folder shall name that file, as a test of a suite or as a file
             * kept out of the build with its reason. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"; }
        @Characteristics { type = RequirementType::quality; rationale = "A test file that no build file names is never run by the build, and nothing says so."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyTestFileIsRunByATarget by toolchain;

    verification def test_every_test_file_is_run_by_a_target {
        subject tools : Toolchain;
        objective { verify everyTestFileIsRunByATarget; }
    }

    verification def test_every_test_file_is_run_by_a_target_or_by_the_test_task {
        subject tools : Toolchain;
        objective { verify everyTestFileIsRunByATarget; }
    }
}
