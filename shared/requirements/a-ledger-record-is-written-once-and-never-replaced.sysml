package ALedgerRecordIsWrittenOnceAndNeverReplaced {
    private import Shared::*;
    private import Traceability::*;

    requirement aLedgerRecordIsWrittenOnceAndNeverReplaced {
        doc /* The run that writes the metering ledger shall add the records of a producer for a day as one new object, with a write that the storage refuses when the object exists, so that no record is replaced or deleted. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-the-metering-ledger-starts-now"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A cost that can be rewritten after the fact cannot be evidence."; }
        frame RecordsAreNotAltered::recordsAreNotAltered;
        subject tools : Toolchain;
    }

    satisfy aLedgerRecordIsWrittenOnceAndNeverReplaced by toolchain;

    verification def test_a_ledger_record_is_written_once_and_never_replaced {
        subject tools : Toolchain;
        objective { verify aLedgerRecordIsWrittenOnceAndNeverReplaced; }
    }
}
