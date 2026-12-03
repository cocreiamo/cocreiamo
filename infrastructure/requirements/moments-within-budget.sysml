package MomentsWithinBudget {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R39'> momentsWithinBudget {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        doc /* The checks of each moment shall be run by a job that
             * cannot exceed the budget of that moment held by this
             * requirement. */
        subject pipe : Pipeline;
        // Each measure is the whole job as the hosting platform reports
        // it, with the installation of the tools; all hold on a hosted
        // runner of a public repository (4 vCPU, 16 GB). Evidence, the
        // successful jobs up to 2026-11-29: the checks 39 s to 95 s, the
        // plan of a change 24 s to 58 s, the plan of every unit 38 s to
        // 114 s, an apply 51 s to 77 s.
        attribute maxCommitMomentSeconds : ISQ::DurationValue = 300 [SI::s];
        attribute maxReviewMomentSeconds : ISQ::DurationValue = 600 [SI::s];
        attribute maxPromotionPlanSeconds : ISQ::DurationValue = 600 [SI::s];
        // An apply that is cut off leaves resources half changed and a
        // state locked: its budget is a last resort, not a target.
        attribute maxPromotionApplySeconds : ISQ::DurationValue = 3600 [SI::s];
        attribute maxRuntimeMomentSeconds : ISQ::DurationValue = 600 [SI::s];
    }

    satisfy momentsWithinBudget by infrastructure.pipeline;

    verification def test_moments_within_budget {
        subject sys : System;
        objective { verify momentsWithinBudget; }
    }
}
