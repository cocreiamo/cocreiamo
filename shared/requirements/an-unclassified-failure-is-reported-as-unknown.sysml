package AnUnclassifiedFailureIsReportedAsUnknown {
    private import Shared::*;
    private import Traceability::*;

    requirement anUnclassifiedFailureIsReportedAsUnknown {
        doc /* The triage of a failed run shall classify the failure from the end of the log of the failed step and the commit it ran on, and report as unknown a failure it cannot classify, never guessing a class. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-test-health-register-triage-and-sheriff"; }
        @Characteristics { type = RequirementType::quality; rationale = "A guessed class sends the work to the wrong act."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy anUnclassifiedFailureIsReportedAsUnknown by toolchain;

    verification def test_an_unclassified_failure_is_reported_as_unknown {
        subject tools : Toolchain;
        objective { verify anUnclassifiedFailureIsReportedAsUnknown; }
    }
}
