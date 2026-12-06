package DueDatesBecomeWorkItems {
    private import Shared::*;
    private import Traceability::*;

    requirement dueDatesBecomeWorkItems {
        doc /* The due scan shall write one open work record naming its source for every date, in a
             * deadline register, a credential rotation declaration, a dispensation, a flaky-test
             * register, a work record or a future record, that falls within the lead time of its
             * source, and none for a date beyond it, so that nothing recurring depends on anyone's
             * memory. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "A date in a file that nobody reads again is a missed deadline."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy dueDatesBecomeWorkItems by toolchain;

    verification def test_due_dates_become_work_items {
        subject tools : Toolchain;
        objective { verify dueDatesBecomeWorkItems; }
    }
}
