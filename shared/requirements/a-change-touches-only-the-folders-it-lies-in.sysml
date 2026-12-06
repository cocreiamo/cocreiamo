package AChangeTouchesOnlyTheFoldersItLiesIn {
    private import Shared::*;
    private import Traceability::*;

    requirement aChangeTouchesOnlyTheFoldersItLiesIn {
        doc /* The change detection of the monorepo shall name as touched only the components that hold a build target the change affects, as the build graph says. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"; }
        @Characteristics { type = RequirementType::functional; rationale = "A change to one folder must not pay for the checks of the others."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aChangeTouchesOnlyTheFoldersItLiesIn by toolchain;

    verification def test_a_change_touches_only_the_folders_it_lies_in {
        subject tools : Toolchain;
        objective { verify aChangeTouchesOnlyTheFoldersItLiesIn; }
    }

}
