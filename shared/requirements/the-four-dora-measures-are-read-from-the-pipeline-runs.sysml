package TheFourDoraMeasuresAreReadFromThePipelineRuns {
    private import Shared::*;
    private import Traceability::*;

    requirement theFourDoraMeasuresAreReadFromThePipelineRuns {
        doc /* The DORA report shall give, per ISO week, from the completed runs on the main branch
             * of the deploy workflows that GitHub holds, the successful deployments, the median
             * minutes from the commit a successful run deploys to the end of that run, the share of
             * completed deployments that failed, and the median minutes from a failed deployment to
             * the end of the next successful run of the same workflow; a cancelled or skipped run is
             * neither a deployment nor a failure, a failure not yet restored is counted as open and
             * never as a restore time, a week with nothing to measure has an empty value and never
             * zero, and a read that fails stops the report and is never taken for an empty history.
             * Information need: does the delivery of a change to the platform improve.
             * Indicator: the four values of each week; decision criterion: the threshold the founder
             * sets, none stated here.
             * Derived measure: the value of the week; function: the count, the share or the median
             * of the runs of the week.
             * Base measure: the run of a deploy workflow; method: the API of GitHub, read with a
             * token that only reads actions; scale: ratio. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "The measures of the records count merges, not deployments; without the runs of the pipeline nobody can say how often the platform changes and how fast it recovers."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first weeks of data.
    }

    satisfy theFourDoraMeasuresAreReadFromThePipelineRuns by toolchain;

    verification def test_the_four_dora_measures_are_read_from_the_pipeline_runs {
        subject tools : Toolchain;
        objective { verify theFourDoraMeasuresAreReadFromThePipelineRuns; }
    }
}
