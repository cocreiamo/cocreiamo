package VerifiedCommitPromotedWithoutHumanStep {
    private import Shared::*;
    private import Traceability::*;

    requirement verifiedCommitPromotedWithoutHumanStep {
        doc /* The pipeline shall promote a verified commit to candidate and
             * to the green branch automatically, without a human step and
             * without a rebuild. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-version-is-published-only-from-an-approved-release-pull-request"; }
        @Characteristics { type = RequirementType::functional; rationale = "A human step in promotion is slow and unverifiable."; }
        frame FounderHasALowCognitiveLoad::founderHasALowCognitiveLoad;
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject gate : ReleaseGate;
    }

    satisfy verifiedCommitPromotedWithoutHumanStep by gate;

    verification def test_verified_commit_promoted_without_human_step {
        subject tools : Toolchain;
        objective { verify verifiedCommitPromotedWithoutHumanStep; }
    }
}
