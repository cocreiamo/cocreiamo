package TheDispatcherSendsOneNoticeWhenTheCapIsReached {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherSendsOneNoticeWhenTheCapIsReached {
        doc /* The dispatcher shall send one notice to the founder when the cap
             * of the day stops the starts, and not one for each waiting
             * record. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::functional; rationale = "A notice for every waiting record fills the founder's attention while the cause is one."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy theDispatcherSendsOneNoticeWhenTheCapIsReached by toolchain;

    verification def test_the_dispatcher_sends_one_notice_when_the_cap_is_reached {
        subject tools : Toolchain;
        objective { verify theDispatcherSendsOneNoticeWhenTheCapIsReached; }
    }
}
