package TheFourDoraMeasuresAreReadFromThePipelineRuns {
    private import Shared::*;
    private import Traceability::*;

    requirement theFourDoraMeasuresAreReadFromThePipelineRuns {
        doc /* The DORA task shall report per ISO week, from the runs on the default branch of the
             * deploy workflows and the merged pull requests that GitHub holds, the successful
             * deployments, the median minutes from the first commit of a merged pull request to
             * its merge, the share of completed deployments that failed, and the median minutes from
             * a failed deployment to the next successful run of the same workflow; a cancelled or
             * skipped run is neither a deployment nor a failure, a failure not yet restored is
             * counted as open and never as a restore time, and a week with nothing to measure has an
             * empty value and never zero. It reads with a token that may only read.
             * Information need: does the way of delivering improve.
             * Indicator: the four values of each week; decision criterion: the threshold the founder
             * sets, none stated here.
             * Derived measure: the value of the week; function: the count, the share or the median
             * of the runs and pull requests of the week.
             * Base measure: the run and the pull request; method: the API of GitHub; scale: ratio. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "Without a value of each measure nobody can say whether the way of delivering improves."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theFourDoraMeasuresAreReadFromThePipelineRuns by toolchain;

    verification def test_deployment_frequency_counts_successful_runs_per_week {
        subject tools : Toolchain;
        objective { verify theFourDoraMeasuresAreReadFromThePipelineRuns; }
    }

    verification def test_change_failure_rate_is_failed_over_completed_deployments {
        subject tools : Toolchain;
        objective { verify theFourDoraMeasuresAreReadFromThePipelineRuns; }
    }

    verification def test_time_to_restore_is_to_the_next_success_of_the_same_workflow {
        subject tools : Toolchain;
        objective { verify theFourDoraMeasuresAreReadFromThePipelineRuns; }
    }

    verification def test_change_lead_time_is_first_commit_to_merge {
        subject tools : Toolchain;
        objective { verify theFourDoraMeasuresAreReadFromThePipelineRuns; }
    }
}
