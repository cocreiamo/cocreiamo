package TheApplyAppliesOnlyTheSavedPlansOfTheListedUnits {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theApplyAppliesOnlyTheSavedPlansOfTheListedUnits {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        doc /* The apply task shall apply only the saved plans of the units
             * that the run lists, refuse a name that is not a unit, and remove
             * the plans afterwards. */
        subject repo : Repository;
    }

    satisfy theApplyAppliesOnlyTheSavedPlansOfTheListedUnits by infrastructure.repository;

    verification def test_the_apply_applies_only_the_saved_plans_of_the_listed_units {
        subject repo : Repository;
        objective { verify theApplyAppliesOnlyTheSavedPlansOfTheListedUnits; }
    }

    verification def test_the_apply_applies_only_the_saved_plans_of_the_listed_units_unit_name {
        subject repo : Repository;
        objective { verify theApplyAppliesOnlyTheSavedPlansOfTheListedUnits; }
    }

    verification def test_the_apply_applies_only_the_saved_plans_of_the_listed_units_directory {
        subject repo : Repository;
        objective { verify theApplyAppliesOnlyTheSavedPlansOfTheListedUnits; }
    }

    verification def test_the_apply_applies_only_the_saved_plans_of_the_listed_units_saved_plan {
        subject repo : Repository;
        objective { verify theApplyAppliesOnlyTheSavedPlansOfTheListedUnits; }
    }

    verification def test_the_apply_applies_only_the_saved_plans_of_the_listed_units_no_unit {
        subject repo : Repository;
        objective { verify theApplyAppliesOnlyTheSavedPlansOfTheListedUnits; }
    }

    verification def test_the_apply_applies_only_the_saved_plans_of_the_listed_units_failure {
        subject repo : Repository;
        objective { verify theApplyAppliesOnlyTheSavedPlansOfTheListedUnits; }
    }
}
