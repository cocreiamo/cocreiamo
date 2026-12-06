package CommitScopeNamesTheComponentsItTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement commitScopeNamesTheComponentsItTouches {
        doc /* The scope of a pull request title shall name the component of the folders its
             * change touches, so that the changelog of each component is generated from its
             * commits. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "Changelogs and release proposals are right only if scopes are."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy commitScopeNamesTheComponentsItTouches by toolchain;

    verification def test_commit_scope_names_the_components_it_touches {
        subject tools : Toolchain;
        objective { verify commitScopeNamesTheComponentsItTouches; }
    }
}
