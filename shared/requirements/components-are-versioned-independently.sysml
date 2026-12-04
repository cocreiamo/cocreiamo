package ComponentsAreVersionedIndependently {
    private import Shared::*;
    private import Traceability::*;

    requirement componentsAreVersionedIndependently {
        doc /* Every releasable folder shall carry its own version, tagged <component>-vX.Y.Z,
             * and a release never raises the version of a folder it does not touch. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "Each component evolves at its own pace."; }
        subject tools : Toolchain;
    }

    satisfy componentsAreVersionedIndependently by toolchain;

    verification def test_components_are_versioned_independently {
        subject tools : Toolchain;
        objective { verify componentsAreVersionedIndependently; }
    }
}
