package EdgeAuditLogIsReadDailyThroughTheApi {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement edgeAuditLogIsReadDailyThroughTheApi {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-patch-times-coverage-floors-and-central-audit-logs"; }
        doc /* The audit log of the edge platform account shall be read through its API once a day by a scheduled workflow that signs in with the token that only reads, shall be kept only encrypted and only once, in the archive of requirement edgeAuditArchiveIsKeptFourHundredDaysInEurope, with no second copy such as a workflow artifact, and its reader shall print the number of entries of each kind of action and no name, and shall fail when the platform refuses the call. */
        subject sys : System;
    }

    satisfy edgeAuditLogIsReadDailyThroughTheApi by infrastructure;

    verification def test_edge_audit_log_is_read_daily_through_the_api {
        subject sys : System;
        objective { verify edgeAuditLogIsReadDailyThroughTheApi; }
    }

    verification def test_edge_audit_log_is_read_daily_through_the_api_detects_violation {
        subject sys : System;
        objective { verify edgeAuditLogIsReadDailyThroughTheApi; }
    }
}
