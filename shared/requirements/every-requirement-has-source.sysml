package EveryRequirementHasSource {
    private import Shared::*;
    private import Traceability::*;

    requirement everyRequirementHasSource {
        doc /* The model shall name a source for every requirement: a clause
             * of a standard by its number, never by its text, a stakeholder
             * requirement, or a decision of the founder. The check faults a
             * source whose kind lacks its fields or names a decision that
             * is no decision id, and warns of a decision recorded as
             * unknown until the founder resolves it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-conformance-lives-in-compliance-profiles"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A requirement without a source cannot be justified or retired."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyRequirementHasSource by toolchain;

    verification def test_every_requirement_has_source {
        subject tools : Toolchain;
        objective { verify everyRequirementHasSource; }
    }
}
