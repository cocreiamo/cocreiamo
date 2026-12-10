package TheSummaryFlagIsTrueOnlyForANonEmptyFile {
    private import Shared::*;
    private import Traceability::*;

    requirement theSummaryFlagIsTrueOnlyForANonEmptyFile {
        doc /* A run shall set its summary flag only when the summary file
             * exists and holds text. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::functional; rationale = "A flag set for an empty summary posts an empty report."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theSummaryFlagIsTrueOnlyForANonEmptyFile by toolchain;

    verification def test_the_summary_flag_is_true_only_for_a_non_empty_file {
        subject tools : Toolchain;
        objective { verify theSummaryFlagIsTrueOnlyForANonEmptyFile; }
    }
}
