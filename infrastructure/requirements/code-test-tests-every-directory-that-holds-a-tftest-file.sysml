package CodeTestTestsEveryDirectoryThatHoldsATftestFile {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement codeTestTestsEveryDirectoryThatHoldsATftestFile {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The code test task shall run the tests of every directory that
             * holds a test file of the infrastructure tool, and fail when one
             * fails. */
        subject repo : Repository;
    }

    satisfy codeTestTestsEveryDirectoryThatHoldsATftestFile by infrastructure.repository;

    verification def test_code_test_tests_every_directory_that_holds_a_tftest_file {
        subject repo : Repository;
        objective { verify codeTestTestsEveryDirectoryThatHoldsATftestFile; }
    }

    verification def test_code_test_tests_every_directory_that_holds_a_tftest_file_passes {
        subject repo : Repository;
        objective { verify codeTestTestsEveryDirectoryThatHoldsATftestFile; }
    }
}
