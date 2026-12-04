package DailyUptimeFromChanges {
    private import Status::*;
    private import Traceability::*;

    requirement dailyUptimeFromChanges {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The uptime of a day shall be the share of the time watched within
             * that day that the address was not down, computed from the changes
             * of state alone; a day not watched at all shall have no value. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy dailyUptimeFromChanges by status.monitor;

    verification def test_daily_uptime_from_changes {
        subject monitor : Monitor;
        objective { verify dailyUptimeFromChanges; }
    }

    verification def test_daily_uptime_from_changes_for_any_history {
        subject monitor : Monitor;
        objective { verify dailyUptimeFromChanges; }
    }

    verification def test_daily_uptime_from_changes_for_any_history_detects_violation {
        subject monitor : Monitor;
        objective { verify dailyUptimeFromChanges; }
    }
}
