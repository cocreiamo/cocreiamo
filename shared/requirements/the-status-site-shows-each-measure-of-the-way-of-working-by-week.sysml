package TheStatusSiteShowsEachMeasureOfTheWayOfWorkingByWeek {
    private import Shared::*;
    private import Traceability::*;

    requirement theStatusSiteShowsEachMeasureOfTheWayOfWorkingByWeek {
        doc /* The status site shall show each measure of the way of working for each week, with the version of its definition, taking every value from the recorded series and none from a hand entry. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-status-portal-and-no-backstage"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder reads the trend of the measures on the status site and not in a file."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : StatusSite;
    }

    satisfy theStatusSiteShowsEachMeasureOfTheWayOfWorkingByWeek by statusSite;

    verification def test_the_status_site_shows_each_measure_of_the_way_of_working_by_week {
        subject tools : StatusSite;
        objective { verify theStatusSiteShowsEachMeasureOfTheWayOfWorkingByWeek; }
    }
}
