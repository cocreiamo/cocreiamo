package EveryDeadlineOfASchemaIsReadByAnAdapterOfTheDueScan {
    private import Shared::*;
    private import Traceability::*;

    // Design approved by the founder in the chat, 2026-12-09, after the explanation of one deadlines
    // port, one adapter per source, a shared schema definition and this check: «si ok».
    requirement everyDeadlineOfASchemaIsReadByAnAdapterOfTheDueScan {
        doc /* Every field of a schema of the repository that uses the shared deadline definition,
             * or is named next_check, expires or due, shall be read by one adapter of the due
             * scan, which turns what it reads into due items, so that no date that someone must
             * act on is written where nothing watches it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "A deadline field added to a register without an adapter is a date that nothing reads again."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy everyDeadlineOfASchemaIsReadByAnAdapterOfTheDueScan by toolchain;

    verification def test_every_deadline_of_a_schema_is_read_by_an_adapter_of_the_due_scan {
        subject tools : Toolchain;
        objective { verify everyDeadlineOfASchemaIsReadByAnAdapterOfTheDueScan; }
    }
}
