package TheShellOfAnAgentStartsWithoutAnySecret {
    private import Shared::*;
    private import Traceability::*;

    requirement theShellOfAnAgentStartsWithoutAnySecret {
        doc /* The shell tool of an agent shall start with an environment that
             * holds no secret. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A shell that inherits the environment of the agent process can print the model key."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute shellInheritsTheAgentEnvironment : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeShellInheritsTheAgentEnvironment { shellInheritsTheAgentEnvironment implies runDoesNotStart }
        attribute agentReadsTheEnvironmentOfItsParent : ScalarValues::Boolean;
        attribute readIsRefused : ScalarValues::Boolean;
        require constraint edgeAgentReadsTheEnvironmentOfItsParent { agentReadsTheEnvironmentOfItsParent implies readIsRefused }
    }

    satisfy theShellOfAnAgentStartsWithoutAnySecret by toolchain;

    verification def test_the_shell_of_an_agent_starts_without_any_secret {
        subject tools : Toolchain;
        objective { verify theShellOfAnAgentStartsWithoutAnySecret; }
    }
}
