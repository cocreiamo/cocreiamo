package TheShellOfAnAgentStartsWithoutAnySecret {
    private import Shared::*;
    private import Traceability::*;

    requirement theShellOfAnAgentStartsWithoutAnySecret {
        doc /* The shell tool of an agent shall start with an environment that
             * holds no secret. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A shell that inherits the environment of the agent process can print the credential of the model service."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy theShellOfAnAgentStartsWithoutAnySecret by toolchain;

    verification def test_the_shell_of_an_agent_starts_without_any_secret {
        subject tools : Toolchain;
        objective { verify theShellOfAnAgentStartsWithoutAnySecret; }
    }
}
