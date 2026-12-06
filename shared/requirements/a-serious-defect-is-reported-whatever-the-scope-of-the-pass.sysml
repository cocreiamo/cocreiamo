package ASeriousDefectIsReportedWhateverTheScopeOfThePass {
    private import Shared::*;
    private import Traceability::*;

    requirement aSeriousDefectIsReportedWhateverTheScopeOfThePass {
        doc /* A judge shall report every serious defect it sees in a lot, including one in a part that an earlier pass judged, and block when the defect is of a blocking kind. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::quality; rationale = "Narrowing the scope of a pass must not narrow the duty to report."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aSeriousDefectIsReportedWhateverTheScopeOfThePass by toolchain;

    verification def test_a_serious_defect_is_reported_whatever_the_scope_of_the_pass {
        subject tools : Toolchain;
        objective { verify aSeriousDefectIsReportedWhateverTheScopeOfThePass; }
    }
}
