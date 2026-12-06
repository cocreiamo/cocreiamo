package TheFailureOfACheckNamesTheViolatorAndTheNextStep {
    private import Shared::*;
    private import Traceability::*;

    requirement theFailureOfACheckNamesTheViolatorAndTheNextStep {
        doc /* The failure of a check shall name what violates the rule and say what to do next. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-fitness-functions-are-architectural"; }
        @Characteristics { type = RequirementType::quality; rationale = "A failure that names neither costs a search before any repair."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theFailureOfACheckNamesTheViolatorAndTheNextStep by toolchain;

    verification def test_the_failure_of_a_check_names_the_violator_and_the_next_step {
        subject tools : Toolchain;
        objective { verify theFailureOfACheckNamesTheViolatorAndTheNextStep; }
    }
}
