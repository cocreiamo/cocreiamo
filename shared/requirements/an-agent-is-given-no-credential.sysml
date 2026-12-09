package AnAgentIsGivenNoCredential {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentIsGivenNoCredential {
        doc /* The dispatcher shall give an agent an environment, a home and a
             * prompt that hold no credential. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that holds a credential can act with it outside every boundary."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy anAgentIsGivenNoCredential by toolchain;

    verification def test_an_agent_is_given_no_credential_environment {
        subject tools : Toolchain;
        objective { verify anAgentIsGivenNoCredential; }
    }

    verification def test_an_agent_is_given_no_credential_bus_of_the_launcher_only {
        subject tools : Toolchain;
        objective { verify anAgentIsGivenNoCredential; }
    }

    verification def test_an_agent_is_given_no_credential_home {
        subject tools : Toolchain;
        objective { verify anAgentIsGivenNoCredential; }
    }

    verification def test_an_agent_is_given_no_credential_launched_agent {
        subject tools : Toolchain;
        objective { verify anAgentIsGivenNoCredential; }
    }

    verification def test_an_agent_is_given_no_credential_home_stops_every_start {
        subject tools : Toolchain;
        objective { verify anAgentIsGivenNoCredential; }
    }
}
