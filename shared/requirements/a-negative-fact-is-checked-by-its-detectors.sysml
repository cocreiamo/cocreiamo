package ANegativeFactIsCheckedByItsDetectors {
    private import Shared::*;
    private import Traceability::*;

    requirement aNegativeFactIsCheckedByItsDetectors {
        doc /* A fact no code can derive shall be answered only by a decision of
             * the founder with a day of review; while it is unanswered or past
             * its review, every item that reads it shall be assumed applicable,
             * and a fact answered false shall fail the check when one of its
             * detectors finds what it denies. */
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
}
