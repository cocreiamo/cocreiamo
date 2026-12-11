package AFailedPlanNamesTheUnitAndTheReasonInTheLog {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aFailedPlanNamesTheUnitAndTheReasonInTheLog {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::adr; adr = "0008"; }
        doc /* A plan that fails shall print, in the log of the job, one error
             * line for each unit that failed, one for the Apps that differ from
             * their files and one for the stage that stopped the run, with no
             * value of a resource and no text that a workflow reads as a
             * command. */
        subject repo : Repository;
    }

    satisfy aFailedPlanNamesTheUnitAndTheReasonInTheLog by infrastructure.repository;

    verification def test_a_failed_plan_names_the_unit_and_the_reason_in_the_log {
        subject repo : Repository;
        objective { verify aFailedPlanNamesTheUnitAndTheReasonInTheLog; }
    }

    verification def test_a_failed_plan_names_the_unit_and_the_reason_in_the_log_difference_of_an_app {
        subject repo : Repository;
        objective { verify aFailedPlanNamesTheUnitAndTheReasonInTheLog; }
    }

    verification def test_a_failed_plan_names_the_unit_and_the_reason_in_the_log_stage {
        subject repo : Repository;
        objective { verify aFailedPlanNamesTheUnitAndTheReasonInTheLog; }
    }

    verification def test_a_failed_plan_names_the_unit_and_the_reason_in_the_log_no_command_injection {
        subject repo : Repository;
        objective { verify aFailedPlanNamesTheUnitAndTheReasonInTheLog; }
    }
}
