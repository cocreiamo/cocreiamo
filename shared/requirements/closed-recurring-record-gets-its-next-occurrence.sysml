package ClosedRecurringRecordGetsItsNextOccurrence {
    private import Shared::*;
    private import Traceability::*;

    requirement closedRecurringRecordGetsItsNextOccurrence {
        doc /* The due scan shall follow a work record that carries a recurrence and is closed as done with
             * exactly one new open record, due the recurrence after the due date of the closed one and
             * not after the day it was closed; a record that is dropped ends the recurrence. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "A recurring duty must not end because a person closed one occurrence."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy closedRecurringRecordGetsItsNextOccurrence by toolchain;

    verification def test_closed_recurring_record_gets_its_next_occurrence {
        subject tools : Toolchain;
        objective { verify closedRecurringRecordGetsItsNextOccurrence; }
    }
}
