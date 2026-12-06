package ASilentJudgeIsStartedOnceMore {
    private import Shared::*;
    private import Traceability::*;

    requirement aSilentJudgeIsStartedOnceMore {
        doc /* The dispatcher shall start the judge once more after a silence,
             * and not more than once for the same head commit. */
        frame UnjudgedChange::unjudgedChange;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A lost runner is often chance, and a second start is cheap, but a third would loop."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aSilentJudgeIsStartedOnceMore by toolchain;

    verification def test_a_silent_judge_is_started_once_more {
        subject tools : Toolchain;
        objective { verify aSilentJudgeIsStartedOnceMore; }
    }
}
