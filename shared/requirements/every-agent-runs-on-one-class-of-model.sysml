package EveryAgentRunsOnOneClassOfModel {
    private import Shared::*;
    private import Traceability::*;

    requirement everyAgentRunsOnOneClassOfModel {
        doc /* Every agent of the organization shall run on the one class of model that the organization declares for all roles, and no role asks for a stronger one. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-composition-of-agents"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "One class of model keeps the cost of the work low and predictable."; status = RequirementStatus::proposed; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy everyAgentRunsOnOneClassOfModel by toolchain;

    verification def test_every_agent_runs_on_one_class_of_model {
        subject tools : Toolchain;
        objective { verify everyAgentRunsOnOneClassOfModel; }
    }
}
