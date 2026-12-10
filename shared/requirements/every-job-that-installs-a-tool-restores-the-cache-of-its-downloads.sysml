package EveryJobThatInstallsAToolRestoresTheCacheOfItsDownloads {
    private import Shared::*;
    private import Traceability::*;

    requirement everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads {
        doc /* Every job of a workflow that a pull request, the merge queue
             * or another workflow starts, and that installs a tool whose
             * download is declared, shall restore the cache of that
             * download, and a job that installs a tool whose download asks
             * the REST API of GitHub shall pass the job's token to a step
             * that runs it. The check reads the tools a job installs from
             * the lock files of mise and the setup steps it names; a tool
             * installed another way is for the reviewer. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-ci-downloads-are-cached-by-design"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A download fetched again by every run exhausts the hourly allowance of the GitHub API that every workflow of the repository shares."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads by toolchain;

    verification def test_every_job_that_installs_a_tool_restores_the_cache_of_its_downloads {
        subject tools : Toolchain;
        objective { verify everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads; }
    }
}
