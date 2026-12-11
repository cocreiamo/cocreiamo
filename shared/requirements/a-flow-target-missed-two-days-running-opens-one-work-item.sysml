package AFlowTargetMissedTwoDaysRunningOpensOneWorkItem {
    private import Shared::*;
    private import Traceability::*;

    requirement aFlowTargetMissedTwoDaysRunningOpensOneWorkItem {
        doc /* When a measure of the flow misses its target on each of the days the flow facts
             * name, ending today, for one monorepo, the flow report shall write one open work item
             * for that monorepo and measure, and shall write none while an open record holds the
             * same source. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-flow-is-measured-daily-against-targets"; }
        @Characteristics { type = RequirementType::functional; rationale = "A measure nobody reads changes nothing; a target missed twice becomes work that someone claims and closes."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aFlowTargetMissedTwoDaysRunningOpensOneWorkItem by toolchain;

    verification def test_a_flow_target_missed_two_days_running_opens_one_work_item {
        subject tools : Toolchain;
        objective { verify aFlowTargetMissedTwoDaysRunningOpensOneWorkItem; }
    }
}
