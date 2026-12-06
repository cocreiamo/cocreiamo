package HookRefusesRecursiveRemovalOfTemporaryRoot {
    private import Shared::*;
    private import Traceability::*;

    requirement hookRefusesRecursiveRemovalOfTemporaryRoot {
        doc /* The hook that guards removal shall refuse a recursive rm
             * of a temporary root (/tmp, /var/tmp, the temporary
             * directory variable) or of a glob under one, with one line
             * and exit 2, and allow the removal of a directory named
             * exactly. It judges the commands of the parsed text, in
             * every branch and loop, never a phrase inside a quoted
             * argument; a command built in pieces is for the
             * reviewer. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::functional; rationale = "Removing a whole temporary root destroys other sessions' work."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy hookRefusesRecursiveRemovalOfTemporaryRoot by toolchain;

    verification def test_hook_refuses_recursive_removal_of_temporary_root {
        subject tools : Toolchain;
        objective { verify hookRefusesRecursiveRemovalOfTemporaryRoot; }
    }
}
