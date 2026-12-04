package CloudAuditLogIsKeptFourHundredDaysInEurope {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement cloudAuditLogIsKeptFourHundredDaysInEurope {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-patch-times-coverage-floors-and-central-audit-logs"; }
        doc /* The audit log of the project that holds the state and the keys shall be written by a sink to a log bucket of that project, in the location eu, and the bucket shall keep it at least 400 days; a location or a retention that breaks this shall be refused when the unit is planned. */
        subject store : StateStore;
    }

    satisfy cloudAuditLogIsKeptFourHundredDaysInEurope by infrastructure.stateStore;

    verification def test_cloud_audit_log_is_kept_four_hundred_days_in_europe {
        subject sys : System;
        objective { verify cloudAuditLogIsKeptFourHundredDaysInEurope; }
    }

    verification def test_cloud_audit_log_is_kept_four_hundred_days_in_europe_detects_violation {
        subject sys : System;
        objective { verify cloudAuditLogIsKeptFourHundredDaysInEurope; }
    }
}
