package EdgeAuditArchiveIsKeptFourHundredDaysInEurope {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement edgeAuditArchiveIsKeptFourHundredDaysInEurope {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-patch-times-coverage-floors-and-central-audit-logs"; }
        doc /* The encrypted audit log of the edge platform shall be copied each day to a storage bucket of the project that holds the state, in the location eu, where an object is kept at least 400 days and is never public, and the only identity that may write to that bucket shall be a dedicated one, never the identity of a pull request, reached only from an Environment that the main branch alone enters, with the right to add an object and no other. */
        subject store : StateStore;
    }

    satisfy edgeAuditArchiveIsKeptFourHundredDaysInEurope by infrastructure.stateStore;

    verification def test_edge_audit_archive_is_kept_four_hundred_days_in_europe {
        subject sys : System;
        objective { verify edgeAuditArchiveIsKeptFourHundredDaysInEurope; }
    }

    verification def test_edge_audit_archive_is_kept_four_hundred_days_in_europe_detects_violation {
        subject sys : System;
        objective { verify edgeAuditArchiveIsKeptFourHundredDaysInEurope; }
    }
}
