package GeneratorMapsSourcesToTheAgentTool {
    private import Shared::*;
    private import Traceability::*;

    requirement generatorMapsSourcesToTheAgentTool {
        doc /* The generator shall write for the agent tool the skill with
             * its paths lifted to a list, a rule for a skill that has
             * paths, an agent file for every charter and role with its
             * capabilities mapped to the tool's names and its model, and
             * the instruction file that imports AGENTS.md only when absent;
             * it refuses a source that breaks the open format, a role or
             * charter named after a retired role, and any generated file
             * that names one. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        @Characteristics { type = RequirementType::functional; rationale = "The tool reads generated files, while the neutral sources stay the truth."; }
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy generatorMapsSourcesToTheAgentTool by toolchain;

    verification def test_generator_maps_sources_to_the_agent_tool {
        subject tools : Toolchain;
        objective { verify generatorMapsSourcesToTheAgentTool; }
    }
}
