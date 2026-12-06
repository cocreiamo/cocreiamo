package TheShellOfAnAgentStartsWithoutAnySecret {
    private import Shared::*;
    private import Traceability::*;

    requirement theShellOfAnAgentStartsWithoutAnySecret {
        doc /* The shell tool of an agent shall start with an environment that
             * holds no secret. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A shell that inherits the environment of the agent process can print the credential of the model service."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy theShellOfAnAgentStartsWithoutAnySecret by toolchain;

    verification def test_the_shell_of_an_agent_starts_without_any_secret {
        subject tools : Toolchain;
        objective { verify theShellOfAnAgentStartsWithoutAnySecret; }
    }
}
