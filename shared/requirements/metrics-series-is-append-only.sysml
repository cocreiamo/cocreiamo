package MetricsSeriesIsAppendOnly {
    private import Shared::*;
    private import Traceability::*;

    requirement metricsSeriesIsAppendOnly {
        doc /* The history of the time series of the measures in git shall never hold a commit
             * that deleted or changed a line of it, so that a past value is never rewritten. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A past value that can be rewritten cannot be trusted."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy metricsSeriesIsAppendOnly by toolchain;

    verification def test_metrics_series_is_append_only {
        subject tools : Toolchain;
        objective { verify metricsSeriesIsAppendOnly; }
    }
}
