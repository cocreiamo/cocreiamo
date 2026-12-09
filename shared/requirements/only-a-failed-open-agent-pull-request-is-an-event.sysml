package OnlyAFailedOpenAgentPullRequestIsAnEvent {
    private import Shared::*;
    private import Traceability::*;

    requirement onlyAFailedOpenAgentPullRequestIsAnEvent {
        doc /* The dispatcher shall read as an event only a failed check of an
             * open pull request of an agent, an event whose subject is an
             * identifier and an event whose kind names a role. */
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::functional; rationale = "Text from outside must never become the command or the subject of an agent."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy onlyAFailedOpenAgentPullRequestIsAnEvent by toolchain;

    verification def test_only_a_failed_open_agent_pull_request_is_an_event {
        subject tools : Toolchain;
        objective { verify onlyAFailedOpenAgentPullRequestIsAnEvent; }
    }

    verification def test_only_a_failed_open_agent_pull_request_is_an_event_identifier {
        subject tools : Toolchain;
        objective { verify onlyAFailedOpenAgentPullRequestIsAnEvent; }
    }

    verification def test_only_a_failed_open_agent_pull_request_is_an_event_role {
        subject tools : Toolchain;
        objective { verify onlyAFailedOpenAgentPullRequestIsAnEvent; }
    }

    verification def test_only_a_failed_open_agent_pull_request_is_an_event_unit_name {
        subject tools : Toolchain;
        objective { verify onlyAFailedOpenAgentPullRequestIsAnEvent; }
    }
}
