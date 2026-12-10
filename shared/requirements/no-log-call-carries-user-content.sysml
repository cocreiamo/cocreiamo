package NoLogCallCarriesUserContent {
    private import Shared::*;
    private import Traceability::*;

    requirement noLogCallCarriesUserContent {
        doc /* No call of a console or logger method in the code of the monorepo shall take as an argument a request or response body, form data, a prompt, messages, or a whole request or response object. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-content-ledger-and-logs-are-three-flows-apart"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Logs keep only infrastructure debugging; user text in a log is a copy of the content outside the tenant's store, with the wrong retention and the wrong readers."; status = RequirementStatus::proposed; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy noLogCallCarriesUserContent by toolchain;

    verification def test_no_log_call_carries_user_content {
        subject tools : Toolchain;
        objective { verify noLogCallCarriesUserContent; }
    }

    verification def test_no_log_call_carries_user_content_detects_violation {
        subject tools : Toolchain;
        objective { verify noLogCallCarriesUserContent; }
    }
}
