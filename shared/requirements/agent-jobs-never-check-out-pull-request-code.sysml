package AgentJobsNeverCheckOutPullRequestCode {
    private import Shared::*;
    private import Traceability::*;

    requirement agentJobsNeverCheckOutPullRequestCode {
        doc /* A job of an agent workflow that holds a secret or an
             * environment shall check out only the default branch, and
             * nothing at all in a workflow that runs on a pull request
             * event. */
        frame UntrustedInstruction::untrustedInstruction;
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-nothing-is-trusted-on-a-tag-a-branch-can-write"; }
        @Characteristics { type = RequirementType::quality; rationale = "Code from a pull request must not run where a secret is held."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy agentJobsNeverCheckOutPullRequestCode by toolchain;

    verification def test_agent_jobs_never_check_out_pull_request_code {
        subject tools : Toolchain;
        objective { verify agentJobsNeverCheckOutPullRequestCode; }
    }
}
