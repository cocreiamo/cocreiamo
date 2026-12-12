package ThePlanListsOnlyTheUnitsThatChange {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement thePlanListsOnlyTheUnitsThatChange {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The plan task shall list only the units whose plan changes,
             * print no value of a plan and leave the cache out; in the pipeline,
             * a unit whose state the bucket does not hold shall not be planned,
             * and the run shall say which unit and what the founder runs. */
        subject repo : Repository;
    }

    satisfy thePlanListsOnlyTheUnitsThatChange by infrastructure.repository;

    verification def test_the_plan_lists_only_the_units_that_change {
        subject repo : Repository;
        objective { verify thePlanListsOnlyTheUnitsThatChange; }
    }

    verification def test_the_plan_lists_only_the_units_that_change_no_change {
        subject repo : Repository;
        objective { verify thePlanListsOnlyTheUnitsThatChange; }
    }

    verification def test_the_plan_lists_only_the_units_that_change_excludes_the_cache {
        subject repo : Repository;
        objective { verify thePlanListsOnlyTheUnitsThatChange; }
    }

    verification def test_the_plan_lists_only_the_units_that_change_affected {
        subject repo : Repository;
        objective { verify thePlanListsOnlyTheUnitsThatChange; }
    }

    verification def test_the_plan_lists_only_the_units_that_change_skips_a_unit_without_state {
        subject repo : Repository;
        objective { verify thePlanListsOnlyTheUnitsThatChange; }
    }
}
