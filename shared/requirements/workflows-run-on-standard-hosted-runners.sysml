package WorkflowsRunOnStandardHostedRunners {
    private import Shared::*;
    private import Traceability::*;

    requirement workflowsRunOnStandardHostedRunners {
        doc /* Every workflow shall run on a standard hosted runner of the
             * platform's provider, and none on a larger or self-hosted one. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-no-own-or-larger-runners-for-now"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Own or larger runners cost money and widen the attack surface."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy workflowsRunOnStandardHostedRunners by toolchain;

    verification def test_workflows_run_on_standard_hosted_runners {
        subject tools : Toolchain;
        objective { verify workflowsRunOnStandardHostedRunners; }
    }
}
