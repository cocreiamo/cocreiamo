package InstalledAdaptersMatchTheirSource {
    private import Shared::*;
    private import Traceability::*;

    requirement installedAdaptersMatchTheirSource {
        doc /* The setup shall install the entry of the agent tool's command
             * hook in the committed settings of the project once, keeping
             * every other setting, and its check fails when the entry is
             * missing or names another command, when the adapter it names
             * is not an executable file, or when the git hooks no longer
             * match their configuration. The tests prove the decision on
             * settings given to them; that the manager writes the git hooks
             * is its own. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-30-every-tool-is-an-adapter-of-a-neutral-source"; }
        @Characteristics { type = RequirementType::functional; rationale = "An installed adapter that differs from its source hides a different rule."; }
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy installedAdaptersMatchTheirSource by toolchain;

    verification def test_installed_adapters_match_their_source {
        subject tools : Toolchain;
        objective { verify installedAdaptersMatchTheirSource; }
    }
}
