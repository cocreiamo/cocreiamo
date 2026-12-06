package HookRefusesBarePython {
    private import Shared::*;
    private import Traceability::*;

    requirement hookRefusesBarePython {
        doc /* The hook that guards interpreters shall refuse a command *
             * whose program is python or python3, in every branch, * loop
             * and shell string, with one line and exit 2 that * says to use
             * the task, and allow a phrase that merely * contains the word.
             * An interpreter runs inside a task, * with the pinned tools. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::functional; rationale = "Python runs only through the pinned task, never a stray interpreter."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy hookRefusesBarePython by toolchain;

    verification def test_hook_refuses_bare_python {
        subject tools : Toolchain;
        objective { verify hookRefusesBarePython; }
    }
}
