package ReleaseComesOnlyFromTheGreenOfItsComponent {
    private import Shared::*;
    private import Traceability::*;

    requirement releaseComesOnlyFromTheGreenOfItsComponent {
        doc /* The release of a component shall start only from a commit that the green ref of
             * the component has reached, never from main. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "What is released always passed its own tests and those of its dependencies."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy releaseComesOnlyFromTheGreenOfItsComponent by toolchain;

    verification def test_release_comes_only_from_the_green_of_its_component {
        subject tools : Toolchain;
        objective { verify releaseComesOnlyFromTheGreenOfItsComponent; }
    }
}
