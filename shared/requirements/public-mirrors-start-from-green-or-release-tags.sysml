package PublicMirrorsStartFromGreenOrReleaseTags {
    private import Shared::*;
    private import Traceability::*;

    requirement publicMirrorsStartFromGreenOrReleaseTags {
        doc /* A public mirror of a component shall take its commits only from the green ref
             * of the component or from its release tags, never from main. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "Outsiders never see a commit that failed."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy publicMirrorsStartFromGreenOrReleaseTags by toolchain;

    verification def test_public_mirrors_start_from_green_or_release_tags {
        subject tools : Toolchain;
        objective { verify publicMirrorsStartFromGreenOrReleaseTags; }
    }
}
