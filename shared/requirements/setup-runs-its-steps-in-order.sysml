package SetupRunsItsStepsInOrder {
    private import Shared::*;
    private import Traceability::*;

    requirement setupRunsItsStepsInOrder {
        doc /* The setup task shall run its four steps in order. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::functional; rationale = "A step run before the one it needs fails on a fresh checkout."; }
        subject tools : Toolchain;
    }

    satisfy setupRunsItsStepsInOrder by toolchain;

    verification def test_setup_runs_its_steps_in_order {
        subject tools : Toolchain;
        objective { verify setupRunsItsStepsInOrder; }
    }
}
