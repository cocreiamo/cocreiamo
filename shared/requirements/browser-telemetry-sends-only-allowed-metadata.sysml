package BrowserTelemetrySendsOnlyAllowedMetadata {
    private import Shared::*;
    private import Traceability::*;

    requirement browserTelemetrySendsOnlyAllowedMetadata {
        doc /* The browser telemetry of a site shall send only the fields of an allowlist of metadata (the page path without query or fragment, timings, the type and code of an error, trace and session ids), shall capture no console output and no free-text error message, and shall declare the share of sessions it samples. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-content-ledger-and-logs-are-three-flows-apart"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A filter that removes what it knows lets through the next field that carries what a visitor typed; an allowlist states the good case."; status = RequirementStatus::proposed; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy browserTelemetrySendsOnlyAllowedMetadata by toolchain;

    verification def test_browser_telemetry_sends_only_allowed_metadata {
        subject tools : Toolchain;
        objective { verify browserTelemetrySendsOnlyAllowedMetadata; }
    }

    verification def test_browser_telemetry_sends_only_allowed_metadata_detects_violation {
        subject tools : Toolchain;
        objective { verify browserTelemetrySendsOnlyAllowedMetadata; }
    }
}
