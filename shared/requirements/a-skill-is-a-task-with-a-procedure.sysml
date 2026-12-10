package ASkillIsATaskWithAProcedure {
    private import Shared::*;
    private import Traceability::*;

    requirement aSkillIsATaskWithAProcedure {
        doc /* A skill shall be know-how for a task: its name starts with
             * the activity as a gerund, its description starts with
             * "Use when" followed by the task the agent is doing and
             * states no belief of the organization, and it holds a
             * procedure of at least two numbered rules. A principle that
             * always applies is a line of AGENTS.md and a rule that can
             * be enforced is a check, a hook or a generator; neither is
             * a skill. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-standards-are-a-skill"; }
        @Characteristics { type = RequirementType::quality; rationale = "An agent loads a skill by the task its description names; a declaration of principle is never chosen and costs the context of every session."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy aSkillIsATaskWithAProcedure by toolchain;

    verification def test_a_skill_is_a_task_with_a_procedure {
        subject tools : Toolchain;
        objective { verify aSkillIsATaskWithAProcedure; }
    }
}
