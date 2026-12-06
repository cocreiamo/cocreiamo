package AGuardDeclaresTheGoodCaseAndNeverListsWaysToFail {
    private import Shared::*;
    private import Traceability::*;

    requirement aGuardDeclaresTheGoodCaseAndNeverListsWaysToFail {
        doc /* A guard shall state positively the case it accepts and refuse everything else, enumerating no ways to fail. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-fitness-functions-are-architectural"; }
        @Characteristics { type = RequirementType::quality; rationale = "A list of bad cases is completed one case per review."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aGuardDeclaresTheGoodCaseAndNeverListsWaysToFail by toolchain;

    verification def test_a_guard_declares_the_good_case_and_never_lists_ways_to_fail {
        subject tools : Toolchain;
        objective { verify aGuardDeclaresTheGoodCaseAndNeverListsWaysToFail; }
    }
}
