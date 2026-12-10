package AHookBypassIsRefusedToAnAgentSession {
    private import Shared::*;
    private import Traceability::*;

    requirement aHookBypassIsRefusedToAnAgentSession {
        doc /* The session hook shall refuse a command that skips the git hooks of the repository (no-verify, a hooks path other than the repository's, LEFTHOOK=0), unless an owner lifts it with the break-glass of the session. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        @Characteristics { type = RequirementType::functional; rationale = "A check that blocks is fixed or made lighter, never worked around."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aHookBypassIsRefusedToAnAgentSession by toolchain;

    verification def test_a_hook_bypass_is_refused_to_an_agent_session {
        subject tools : Toolchain;
        objective { verify aHookBypassIsRefusedToAnAgentSession; }
    }
}
