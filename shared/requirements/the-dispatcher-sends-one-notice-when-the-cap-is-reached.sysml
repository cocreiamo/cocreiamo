package TheDispatcherSendsOneNoticeWhenTheCapIsReached {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherSendsOneNoticeWhenTheCapIsReached {
        doc /* The dispatcher shall send one notice to the founder when the
             * brake of the day stops the starts, and not one for each waiting
             * record. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A notice for every waiting record fills the founder's attention while the cause is one."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy theDispatcherSendsOneNoticeWhenTheCapIsReached by toolchain;

    verification def test_the_dispatcher_sends_one_notice_when_the_cap_is_reached {
        subject tools : Toolchain;
        objective { verify theDispatcherSendsOneNoticeWhenTheCapIsReached; }
    }
}
