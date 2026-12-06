package ACodeScanningAlertIsDismissedOnlyAfterTheLineIsRead {
    private import Shared::*;
    private import Traceability::*;

    requirement aCodeScanningAlertIsDismissedOnlyAfterTheLineIsRead {
        doc /* The person or agent that dismisses a code scanning alert as a false positive shall first read the line it names and write the reason beside the dismissal. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A dismissal without a reading hides a real defect behind a reason nobody checked."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aCodeScanningAlertIsDismissedOnlyAfterTheLineIsRead by toolchain;

    verification def test_a_code_scanning_alert_is_dismissed_only_after_the_line_is_read {
        subject tools : Toolchain;
        objective { verify aCodeScanningAlertIsDismissedOnlyAfterTheLineIsRead; }
    }
}
