package TheMonthlyCostReportIsComputedFromTheLedgerAlone {
    private import Shared::*;
    private import Traceability::*;

    requirement theMonthlyCostReportIsComputedFromTheLedgerAlone {
        doc /* The monthly report of the cost per tenant and per service shall be computed from the records of the metering ledger and no other source, and shall refuse a record that does not match the schema of its version. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-the-metering-ledger-starts-now"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Two sources of one cost disagree, and nobody knows which one the report used."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy theMonthlyCostReportIsComputedFromTheLedgerAlone by toolchain;

    verification def test_the_monthly_cost_report_is_computed_from_the_ledger_alone {
        subject tools : Toolchain;
        objective { verify theMonthlyCostReportIsComputedFromTheLedgerAlone; }
    }
}
