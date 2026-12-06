package ADifferenceBetweenTheCopyAndTheRecordedSeriesFailsTheCheckOfTheCopy {
    private import Shared::*;
    private import Traceability::*;

    requirement aDifferenceBetweenTheCopyAndTheRecordedSeriesFailsTheCheckOfTheCopy {
        doc /* The check of the copy of the metrics series in the product shall fail on every difference between the copy and the recorded series, which stays the reference. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-observability-and-metering-are-capabilities-of-anima"; }
        @Characteristics { type = RequirementType::quality; rationale = "A copy that drifts from its reference misleads whoever reads it."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : ProductObservability;
    }

    satisfy aDifferenceBetweenTheCopyAndTheRecordedSeriesFailsTheCheckOfTheCopy by observability;

    verification def test_a_difference_between_the_copy_and_the_recorded_series_fails_the_check_of_the_copy {
        subject tools : ProductObservability;
        objective { verify aDifferenceBetweenTheCopyAndTheRecordedSeriesFailsTheCheckOfTheCopy; }
    }
}
