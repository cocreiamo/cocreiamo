package SkillsFollowTheOpenFormat {
    private import Shared::*;
    private import Traceability::*;

    requirement skillsFollowTheOpenFormat {
        doc /* Every skill shall be a directory named like the skill that
             * holds SKILL.md in the Agent Skills open format: only the
             * fields of its specification at the top level, a name equal
             * to the directory, and what the organization adds held in
             * metadata as strings. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Any tool that reads the open format must be able to read our skills."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy skillsFollowTheOpenFormat by toolchain;

    verification def test_skills_follow_the_open_format {
        subject tools : Toolchain;
        objective { verify skillsFollowTheOpenFormat; }
    }
}
