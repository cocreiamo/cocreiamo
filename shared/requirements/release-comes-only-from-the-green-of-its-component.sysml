package ReleaseComesOnlyFromTheGreenOfItsComponent {
    private import Shared::*;
    private import Traceability::*;

    requirement releaseComesOnlyFromTheGreenOfItsComponent {
        doc /* A component shall be released only from a commit that its green ref has
             * reached, never from main. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "What is released always passed its own tests and those of its dependencies."; }
        subject tools : Toolchain;
    }

    satisfy releaseComesOnlyFromTheGreenOfItsComponent by toolchain;

    verification def test_release_comes_only_from_the_green_of_its_component {
        subject tools : Toolchain;
        objective { verify releaseComesOnlyFromTheGreenOfItsComponent; }
    }
}
