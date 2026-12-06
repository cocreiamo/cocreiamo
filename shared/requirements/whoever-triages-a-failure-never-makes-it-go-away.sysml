package WhoeverTriagesAFailureNeverMakesItGoAway {
    private import Shared::*;
    private import Traceability::*;

    requirement whoeverTriagesAFailureNeverMakesItGoAway {
        doc /* Whoever triages a failed run shall not delete, skip or weaken the test or the check, set a threshold to pass, or change what is required. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-test-health-register-triage-and-sheriff"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A failure removed instead of understood returns without a signal."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy whoeverTriagesAFailureNeverMakesItGoAway by toolchain;

    verification def test_whoever_triages_a_failure_never_makes_it_go_away {
        subject tools : Toolchain;
        objective { verify whoeverTriagesAFailureNeverMakesItGoAway; }
    }
}
