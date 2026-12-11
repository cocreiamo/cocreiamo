package FlowIsMeasuredDailyFromTheReadOfEachMonorepo {
    private import Shared::*;
    private import Traceability::*;

    requirement flowIsMeasuredDailyFromTheReadOfEachMonorepo {
        doc /* The flow report shall compute, once a day and for each monorepo named in the flow
             * facts, from one bounded and cached read of the platform's interface: the lead time
             * from a pull request opened to merged (median and 85th percentile), the open pull
             * requests of agents by age, the share of merged pull requests with no failed required
             * run and no ejection from the queue, the ejections from the queue by cause, the failed
             * runs by cause (rate limit, server error of the platform, flaky, real), the duration of
             * a queue run, and the open work records that wait on the founder; it shall write each
             * value beside its target, and a value it cannot read as empty, never as zero.
             * Information need: does the work flow from the brief to main without waiting.
             * Indicator: each measure against its target of the flow facts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-flow-is-measured-daily-against-targets"; }
        @Characteristics { type = RequirementType::functional; rationale = "Flow was lost to flaky ejections, conflicts and pull requests nobody moved, and none of it was measured."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy flowIsMeasuredDailyFromTheReadOfEachMonorepo by toolchain;

    verification def test_flow_is_measured_daily_from_the_read_of_each_monorepo {
        subject tools : Toolchain;
        objective { verify flowIsMeasuredDailyFromTheReadOfEachMonorepo; }
    }
}
