package ReleasedArtefactsCarryProvenanceAndBillOfMaterials {
    private import Shared::*;
    private import Traceability::*;

    requirement releasedArtefactsCarryProvenanceAndBillOfMaterials {
        doc /* Every released artefact, that is every publication from main, shall carry a
             * signed provenance attestation and a bill of materials, published with it and
             * verifiable by anyone. The preview of a pull request is not a release
             * (aPreviewIsNeverAttested). */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "An adopter can verify where an artefact came from and what it holds."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy releasedArtefactsCarryProvenanceAndBillOfMaterials by toolchain;

    verification def test_released_artefacts_carry_provenance_and_bill_of_materials {
        subject tools : Toolchain;
        objective { verify releasedArtefactsCarryProvenanceAndBillOfMaterials; }
    }
}
