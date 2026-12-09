package RollbackRestoresThePreviousDigest {
    private import Shared::*;
    private import Traceability::*;

    requirement rollbackRestoresThePreviousDigest {
        doc /* A rollback shall restore the previous released digest; the code is corrected
             * forward by a new pull request, and a green ref never moves backwards. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "History stays true and the last good artefact is always one step away."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy rollbackRestoresThePreviousDigest by toolchain;

    verification def test_rollback_restores_the_previous_digest {
        subject tools : Toolchain;
        objective { verify rollbackRestoresThePreviousDigest; }
    }
}
