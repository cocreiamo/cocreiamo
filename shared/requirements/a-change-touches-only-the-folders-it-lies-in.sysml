package AChangeTouchesOnlyTheFoldersItLiesIn {
    private import Shared::*;
    private import Traceability::*;

    requirement aChangeTouchesOnlyTheFoldersItLiesIn {
        doc /* The change detection of the monorepo shall name a folder as touched when a changed path lies under it, and the workflow shared by the two sites touches both of them. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo"; }
        @Characteristics { type = RequirementType::functional; rationale = "A change to one folder must not pay for the checks of the others."; }
        subject tools : Toolchain;
    }

    satisfy aChangeTouchesOnlyTheFoldersItLiesIn by toolchain;

    verification def test_a_change_touches_only_the_folders_it_lies_in {
        subject tools : Toolchain;
        objective { verify aChangeTouchesOnlyTheFoldersItLiesIn; }
    }

    verification def test_components_lists_the_touched_folders {
        subject tools : Toolchain;
        objective { verify aChangeTouchesOnlyTheFoldersItLiesIn; }
    }
}
