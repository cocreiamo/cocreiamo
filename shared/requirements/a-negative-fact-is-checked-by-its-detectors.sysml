package ANegativeFactIsCheckedByItsDetectors {
    private import Shared::*;
    private import Traceability::*;

    requirement aNegativeFactIsCheckedByItsDetectors {
        doc /* A fact no code can derive shall take its answer only from a decision
             * of the founder with a day of review, hold every item that reads it
             * applicable while it is unanswered or past its review, and fail
             * the check when it is answered false and one of its detectors finds
             * what it denies. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "A declared negative that the code contradicts hides a duty; an unanswered fact must never hide one."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aNegativeFactIsCheckedByItsDetectors by toolchain;

    verification def test_a_negative_fact_is_checked_by_its_detectors {
        subject tools : Toolchain;
        objective { verify aNegativeFactIsCheckedByItsDetectors; }
    }

    verification def test_runs_wordpress_cannot_be_denied_beside_a_theme {
        subject tools : Toolchain;
        objective { verify aNegativeFactIsCheckedByItsDetectors; }
    }
}
