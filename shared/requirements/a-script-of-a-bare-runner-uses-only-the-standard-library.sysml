package AScriptOfABareRunnerUsesOnlyTheStandardLibrary {
    private import Shared::*;
    private import Traceability::*;

    requirement aScriptOfABareRunnerUsesOnlyTheStandardLibrary {
        doc /* A script that a workflow runs on a bare runner shall import only
             * the standard library of its language and the modules beside it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A bare runner has no package installed, so any other import fails there only."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy aScriptOfABareRunnerUsesOnlyTheStandardLibrary by toolchain;

    verification def test_a_script_of_a_bare_runner_uses_only_the_standard_library {
        subject tools : Toolchain;
        objective { verify aScriptOfABareRunnerUsesOnlyTheStandardLibrary; }
    }
}
