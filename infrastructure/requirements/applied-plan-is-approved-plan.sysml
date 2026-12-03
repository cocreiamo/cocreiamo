package AppliedPlanIsApprovedPlan {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R26'> appliedPlanIsApprovedPlan {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0007"; }
        doc /* The plan that is applied shall be the saved plan the
             * maintainer approved, not a plan made again after the
             * approval. */
        subject pipe : Pipeline;
    }

    satisfy appliedPlanIsApprovedPlan by infrastructure.pipeline;

    verification def test_applied_plan_is_approved_plan {
        subject sys : System;
        objective { verify appliedPlanIsApprovedPlan; }
    }
}
