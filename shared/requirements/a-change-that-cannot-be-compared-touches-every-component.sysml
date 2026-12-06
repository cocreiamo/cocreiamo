package AChangeThatCannotBeComparedTouchesEveryComponent {
    private import Shared::*;
    private import Traceability::*;

    requirement aChangeThatCannotBeComparedTouchesEveryComponent {
        doc /* The change detection of the monorepo shall name every component as touched when the change has no common ancestor with its base. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"; }
        @Characteristics { type = RequirementType::functional; rationale = "A change that cannot be compared cannot be proven to leave any component untouched."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aChangeThatCannotBeComparedTouchesEveryComponent by toolchain;

    verification def test_a_change_that_cannot_be_compared_touches_every_component {
        subject tools : Toolchain;
        objective { verify aChangeThatCannotBeComparedTouchesEveryComponent; }
    }
}
