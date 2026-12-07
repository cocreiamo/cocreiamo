package ALotWithoutAVerdictOfSuccessIsNeverMerged {
    private import Shared::*;
    private import Traceability::*;

    requirement aLotWithoutAVerdictOfSuccessIsNeverMerged {
        doc /* The merge queue shall merge no lot whose head commit has no
             * verdict of success. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A silent judge must block the merge, never let the lot through."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aLotWithoutAVerdictOfSuccessIsNeverMerged by toolchain;

    verification def test_a_lot_without_a_verdict_of_success_is_never_merged {
        subject tools : Toolchain;
        objective { verify aLotWithoutAVerdictOfSuccessIsNeverMerged; }
    }
}
