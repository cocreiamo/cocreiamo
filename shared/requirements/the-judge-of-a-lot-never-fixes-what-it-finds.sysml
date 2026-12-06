package TheJudgeOfALotNeverFixesWhatItFinds {
    private import Shared::*;
    private import Traceability::*;

    requirement theJudgeOfALotNeverFixesWhatItFinds {
        doc /* The judge of a lot shall write findings as the brief of a fix, never changing the code of the lot it judges. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A judge that fixes judges its own work in the next pass."; status = RequirementStatus::proposed; }
        frame WhoeverJudgesAChangeIsIndependentOfWhoeverWroteIt::whoeverJudgesAChangeIsIndependentOfWhoeverWroteIt;
        subject tools : Toolchain;
    }

    satisfy theJudgeOfALotNeverFixesWhatItFinds by toolchain;

    verification def test_the_judge_of_a_lot_never_fixes_what_it_finds {
        subject tools : Toolchain;
        objective { verify theJudgeOfALotNeverFixesWhatItFinds; }
    }
}
