package ScriptCarryingADeniedCommandIsRefused {
    private import Shared::*;
    private import Traceability::*;

    requirement scriptCarryingADeniedCommandIsRefused {
        doc /* The hook that guards scripts shall refuse the run of a script
             * file that carries a command a guard refused, naming the rule
             * on denials. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::functional; rationale = "A script must not carry what a command guard would refuse."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy scriptCarryingADeniedCommandIsRefused by toolchain;

    verification def test_script_carrying_a_denied_command_is_refused {
        subject tools : Toolchain;
        objective { verify scriptCarryingADeniedCommandIsRefused; }
    }
}
