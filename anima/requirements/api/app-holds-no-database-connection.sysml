package AppHoldsNoDatabaseConnection {
    private import Anima::*;
    private import Traceability::*;

    requirement appHoldsNoDatabaseConnection {
        doc /* An App shall hold no database connection. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An App that connects to a database bypasses the boundary the gateway enforces."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_app_holds_no_database_connection {
        subject sys : System;
        objective { verify appHoldsNoDatabaseConnection; }
    }
}
