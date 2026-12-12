package EverySiteZoneSendsEarlyHints {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everySiteZoneSendsEarlyHints {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        doc /* The cell module shall turn Early Hints on for every zone from
             * which one of its sites is served, and shall refuse a site that
             * lies in no zone of the cell, whose setting it cannot make. */
        subject repo : Repository;
    }

    satisfy everySiteZoneSendsEarlyHints by infrastructure.repository;

    verification def test_every_site_zone_sends_early_hints {
        subject repo : Repository;
        objective { verify everySiteZoneSendsEarlyHints; }
    }

    verification def test_every_site_zone_sends_early_hints_detects_violation {
        subject repo : Repository;
        objective { verify everySiteZoneSendsEarlyHints; }
    }
}
