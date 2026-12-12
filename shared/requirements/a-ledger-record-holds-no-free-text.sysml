package ALedgerRecordHoldsNoFreeText {
    private import Shared::*;
    private import Traceability::*;

    requirement aLedgerRecordHoldsNoFreeText {
        doc /* Every field of a record of the metering ledger shall have a structured kind (a timestamp, a trace, an identifier, a codename, a count, a decimal or a closed list), so that no prompt, response, document or other text a user wrote can be stored in it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-the-metering-ledger-starts-now"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The ledger is kept for ever and read by the reports: content written there could never be erased."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy aLedgerRecordHoldsNoFreeText by toolchain;

    verification def test_a_ledger_record_holds_no_free_text {
        subject tools : Toolchain;
        objective { verify aLedgerRecordHoldsNoFreeText; }
    }
}
