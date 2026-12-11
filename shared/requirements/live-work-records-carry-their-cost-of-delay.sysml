package LiveWorkRecordsCarryTheirCostOfDelay {
    private import Shared::*;
    private import Traceability::*;

    requirement liveWorkRecordsCarryTheirCostOfDelay {
        doc /* The work check shall fault a work record still to be done that lacks its value, time criticality, risk reduction or size, and any such number outside 1, 2, 3, 5, 8, 13 and 20, and the work index shall list the records of each state in decreasing order of weighted shortest job first. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-the-queue-never-stalls"; }
        @Characteristics { type = RequirementType::functional; rationale = "The order of the backlog is the cost of delay, not the order of arrival."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy liveWorkRecordsCarryTheirCostOfDelay by toolchain;

    verification def test_live_work_records_carry_their_cost_of_delay {
        subject tools : Toolchain;
        objective { verify liveWorkRecordsCarryTheirCostOfDelay; }
    }
}
