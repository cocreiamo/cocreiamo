package AReportingPageLoadsNoTelemetry {
    private import Shared::*;
    private import Traceability::*;

    requirement aReportingPageLoadsNoTelemetry {
        doc /* A page through which a person reports a concern (whistleblowing) shall load no telemetry script and open no connection to a telemetry receiver. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-content-ledger-and-logs-are-three-flows-apart"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Whoever reports a wrongdoing is protected by confidentiality; a record of their visit is a trace of who reported."; status = RequirementStatus::proposed; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy aReportingPageLoadsNoTelemetry by toolchain;

    verification def test_a_reporting_page_loads_no_telemetry {
        subject tools : Toolchain;
        objective { verify aReportingPageLoadsNoTelemetry; }
    }

    verification def test_a_reporting_page_loads_no_telemetry_detects_violation {
        subject tools : Toolchain;
        objective { verify aReportingPageLoadsNoTelemetry; }
    }
}
