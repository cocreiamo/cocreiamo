package HooksFollowTheNeutralContract {
    private import Shared::*;
    private import Traceability::*;

    requirement hooksFollowTheNeutralContract {
        doc /* Every file at the top of hooks/ shall be an executable
             * that names on its second line whether it reads a command
             * or file paths, allow an empty command with no output,
             * refuse only by exit 2 with one line on the error output,
             * and be tried by a test; no hook reads the input format of
             * a tool of any vendor. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-30-every-tool-is-an-adapter-of-a-neutral-source"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Every adapter relies on one contract, so each hook must follow it."; }
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy hooksFollowTheNeutralContract by toolchain;

    verification def test_hooks_follow_the_neutral_contract {
        subject tools : Toolchain;
        objective { verify hooksFollowTheNeutralContract; }
    }
}
