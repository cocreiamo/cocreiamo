package ReleasedArtefactsAreReferencedByDigest {
    private import Shared::*;
    private import Traceability::*;

    requirement releasedArtefactsAreReferencedByDigest {
        doc /* A released artefact shall be published, copied and deployed by its digest,
             * never by a moving tag. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "What runs is exactly what was tested and attested."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy releasedArtefactsAreReferencedByDigest by toolchain;

    verification def test_released_artefacts_are_referenced_by_digest {
        subject tools : Toolchain;
        objective { verify releasedArtefactsAreReferencedByDigest; }
    }
}
