package ACheckIsNeverDeletedOrWeakenedToMakeAChangePass {
    private import Shared::*;
    private import Traceability::*;

    requirement aCheckIsNeverDeletedOrWeakenedToMakeAChangePass {
        doc /* No one who lightens a moment, repairs a red check or triages a failed run shall delete, skip or weaken a check, set a threshold to pass or change what is required; a test that is too slow moves to the moment it belongs to. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-running-tests-standard"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A check removed to make a change pass leaves its rule unchecked and returns the failure unseen."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
        // Complements agentChangesPassTheChecksAndCannotWeakenThem of the architecture model, which requires the founder to approve a change to a check.
        // Sources of the rule: running-tests rule 10, triaging-a-failed-run rule 8 and running-a-lot rule 19.
    }

    satisfy aCheckIsNeverDeletedOrWeakenedToMakeAChangePass by toolchain;

    verification def test_a_check_is_never_deleted_or_weakened_to_make_a_change_pass {
        subject tools : Toolchain;
        objective { verify aCheckIsNeverDeletedOrWeakenedToMakeAChangePass; }
    }
}
