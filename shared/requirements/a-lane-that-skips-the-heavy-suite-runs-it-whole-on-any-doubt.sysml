package ALaneThatSkipsTheHeavySuiteRunsItWholeOnAnyDoubt {
    private import Shared::*;
    private import Traceability::*;

    requirement aLaneThatSkipsTheHeavySuiteRunsItWholeOnAnyDoubt {
        doc /* A lane of the merge queue that skips the heavy suite for a text-only entry shall run the whole suite when a file lies outside the declared text-only paths, when the list of files cannot be told or when the job fails. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-github-native-merge-queue-is-the-default"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Skipping the suite on a doubt lets a defect reach the main line."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aLaneThatSkipsTheHeavySuiteRunsItWholeOnAnyDoubt by toolchain;

    verification def test_a_lane_that_skips_the_heavy_suite_runs_it_whole_on_any_doubt {
        subject tools : Toolchain;
        objective { verify aLaneThatSkipsTheHeavySuiteRunsItWholeOnAnyDoubt; }
    }
}
