package CostAndStatusAlertsBecomeWorkRecords {
    private import Shared::*;
    private import Traceability::*;

    requirement costAndStatusAlertsBecomeWorkRecords {
        doc /* A spending threshold crossed, a quota near its end and a status check of a live
             * service that fails shall each open or update one work record through a pull
             * request, naming what crossed and linking its evidence. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "An alert that lands only in an inbox is missed; the backlog is where work is seen."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy costAndStatusAlertsBecomeWorkRecords by toolchain;

    verification def test_cost_and_status_alerts_become_work_records {
        subject tools : Toolchain;
        objective { verify costAndStatusAlertsBecomeWorkRecords; }
    }
}
