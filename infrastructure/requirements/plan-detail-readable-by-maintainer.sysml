package PlanDetailReadableByMaintainer {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R27'> planDetailReadableByMaintainer {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0007"; }
        doc /* The maintainer shall be able to read the full detail of
             * any saved plan with one command, using only their own
             * sign-in. */
        subject pipe : Pipeline;
    }

    satisfy planDetailReadableByMaintainer by infrastructure.pipeline;

    verification def test_R27_plan_detail_readable_by_maintainer {
        subject sys : System;
        objective { verify planDetailReadableByMaintainer; }
    }
}
