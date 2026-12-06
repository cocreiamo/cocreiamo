package EveryComponentHasAManifestEntryAndABuildTarget {
    private import Shared::*;
    private import Traceability::*;

    requirement everyComponentHasAManifestEntryAndABuildTarget {
        doc /* Every component shall have an entry in the release manifest and
             * a build target. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A component outside the manifest is never released."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyComponentHasAManifestEntryAndABuildTarget by toolchain;

    verification def test_every_component_has_a_manifest_entry_and_a_build_target {
        subject tools : Toolchain;
        objective { verify everyComponentHasAManifestEntryAndABuildTarget; }
    }
}
