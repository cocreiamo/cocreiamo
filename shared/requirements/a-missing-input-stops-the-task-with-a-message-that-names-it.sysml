package AMissingInputStopsTheTaskWithAMessageThatNamesIt {
    private import Shared::*;
    private import Traceability::*;

    requirement aMissingInputStopsTheTaskWithAMessageThatNamesIt {
        doc /* A task or a check that lacks an input it needs shall stop with a message that names the input and never use a silent default. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-fitness-functions-are-architectural"; }
        @Characteristics { type = RequirementType::quality; rationale = "A silent default turns a missing input into a wrong result that nobody sees."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aMissingInputStopsTheTaskWithAMessageThatNamesIt by toolchain;

    verification def test_a_missing_input_stops_the_task_with_a_message_that_names_it {
        subject tools : Toolchain;
        objective { verify aMissingInputStopsTheTaskWithAMessageThatNamesIt; }
    }
}
