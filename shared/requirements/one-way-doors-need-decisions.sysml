package OneWayDoorsNeedDecisions {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R24'> oneWayDoorsNeedDecisions {
        doc /* Every command of the workflows and tasks of the
             * repository that matches a one-way door shall be named by
             * a decision of the founder that authorises it; a decision
             * that awaits confirmation never covers a door. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A command that opens a door must be authorised by the founder."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy oneWayDoorsNeedDecisions by toolchain;

    verification def test_R24_one_way_doors_need_decisions {
        subject tools : Toolchain;
        objective { verify oneWayDoorsNeedDecisions; }
    }
}
