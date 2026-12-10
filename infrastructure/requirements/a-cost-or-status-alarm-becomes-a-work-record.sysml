package ACostOrStatusAlarmBecomesAWorkRecord {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aCostOrStatusAlarmBecomesAWorkRecord {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first"; }
        doc /* The daily drift check shall write every heartbeat that is down
             * and every threshold of the budget that was crossed as a problem
             * report in one pull request, updated while it is open, naming
             * shares of the budget and never an amount, and failing the step
             * when a service cannot be read. */
        subject repo : Repository;
    }

    satisfy aCostOrStatusAlarmBecomesAWorkRecord by infrastructure.repository;

    verification def test_a_cost_or_status_alarm_becomes_a_work_record {
        subject repo : Repository;
        objective { verify aCostOrStatusAlarmBecomesAWorkRecord; }
    }

    verification def test_a_cost_or_status_alarm_becomes_a_work_record_detects_violation {
        subject repo : Repository;
        objective { verify aCostOrStatusAlarmBecomesAWorkRecord; }
    }
}
