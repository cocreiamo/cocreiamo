package EveryWorkItemSatisfiesRequirement {
    private import Shared::*;
    private import Traceability::*;

    requirement everyWorkItemSatisfiesRequirement {
        doc /* Every work record of type work-item shall name the requirements of
         * the model that it satisfies, or say that it satisfies none and
         * give the reason. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-conformance-lives-in-compliance-profiles"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Work must trace forward to the requirement it advances."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyWorkItemSatisfiesRequirement by toolchain;

    verification def test_every_work_item_satisfies_requirement {
        subject tools : Toolchain;
        objective { verify everyWorkItemSatisfiesRequirement; }
    }
}
