package ADifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aDifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The plan task shall fail the run when an App differs from its
             * file, and report a difference of a merge setting as a change. */
        subject repo : Repository;
    }

    satisfy aDifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange by infrastructure.repository;

    verification def test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change {
        subject repo : Repository;
        objective { verify aDifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange; }
    }

    verification def test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change_merge_setting {
        subject repo : Repository;
        objective { verify aDifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange; }
    }

    verification def test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change_apps_match {
        subject repo : Repository;
        objective { verify aDifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange; }
    }

    verification def test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change_one_line_each {
        subject repo : Repository;
        objective { verify aDifferenceOfAnAppIsAFailureAndOfAMergeSettingAChange; }
    }
}
