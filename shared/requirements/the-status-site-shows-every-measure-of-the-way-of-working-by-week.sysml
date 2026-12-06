package TheStatusSiteShowsEveryMeasureOfTheWayOfWorkingByWeek {
    private import Shared::*;
    private import Traceability::*;

    requirement theStatusSiteShowsEveryMeasureOfTheWayOfWorkingByWeek {
        doc /* The status site shall show each measure of the way of working by week with the version of its definition, read from the series kept in the repository, and no value typed by hand. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-status-portal-and-no-backstage"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder reads the trend of the measures on the status site and not in a file."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theStatusSiteShowsEveryMeasureOfTheWayOfWorkingByWeek by toolchain;

    verification def test_the_status_site_shows_every_measure_of_the_way_of_working_by_week {
        subject tools : Toolchain;
        objective { verify theStatusSiteShowsEveryMeasureOfTheWayOfWorkingByWeek; }
    }
}
