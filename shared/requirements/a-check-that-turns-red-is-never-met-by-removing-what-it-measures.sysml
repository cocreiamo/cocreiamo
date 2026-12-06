package ACheckThatTurnsRedIsNeverMetByRemovingWhatItMeasures {
    private import Shared::*;
    private import Traceability::*;

    requirement aCheckThatTurnsRedIsNeverMetByRemovingWhatItMeasures {
        doc /* An author whose change turns a check red shall repair the cause, never removing or weakening what the check measures and never touching the history of a pushed branch. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-the-flow-of-a-lot-is-written-once"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A limit that says only too much is met by removing what it measures, and nothing is repaired."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aCheckThatTurnsRedIsNeverMetByRemovingWhatItMeasures by toolchain;

    verification def test_a_check_that_turns_red_is_never_met_by_removing_what_it_measures {
        subject tools : Toolchain;
        objective { verify aCheckThatTurnsRedIsNeverMetByRemovingWhatItMeasures; }
    }
}
