package EveryCheckSeenToFail {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R4'> everyCheckSeenToFail {
        doc /* Every test that verifies a requirement shall have a case
             * that feeds the check a deliberately wrong input and shows
             * that the check reports the fault. A test that is a case of a
             * test that has one is covered; any other test without one is
             * named in a list that only shrinks. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-fitness-functions-are-architectural"; }
        @Characteristics { type = RequirementType::quality; rationale = "A check never seen to fail may be checking nothing."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyCheckSeenToFail by toolchain;

    verification def test_R4_every_check_seen_to_fail {
        subject tools : Toolchain;
        objective { verify everyCheckSeenToFail; }
    }
}
