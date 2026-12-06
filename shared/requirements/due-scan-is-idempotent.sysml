package DueScanIsIdempotent {
    private import Shared::*;
    private import Traceability::*;

    requirement dueScanIsIdempotent {
        doc /* The due scan shall write at most one record for a source and a due date, whatever the
             * state of the records that exist: running it again, or after the record is closed,
             * writes nothing, and a date that moves in its source writes a new record. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::quality; rationale = "A scan that runs every day must never file the same thing twice."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy dueScanIsIdempotent by toolchain;

    verification def test_due_scan_is_idempotent {
        subject tools : Toolchain;
        objective { verify dueScanIsIdempotent; }
    }
}
