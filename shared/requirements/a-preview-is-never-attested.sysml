package APreviewIsNeverAttested {
    private import Shared::*;
    private import Traceability::*;

    requirement aPreviewIsNeverAttested {
        doc /* The preview of a site built for a pull request is not a release: it shall carry
             * no provenance attestation and no bill of materials, since it is built from code
             * not yet approved; only a publication from main is a release. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-a-preview-is-not-a-release"; }
        @Characteristics { type = RequirementType::quality; rationale = "An attestation tells an adopter that an artefact came from the approved build; a preview of unreviewed code must never carry one."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy aPreviewIsNeverAttested by toolchain;

    verification def test_a_preview_is_never_attested {
        subject tools : Toolchain;
        objective { verify aPreviewIsNeverAttested; }
    }
}
