package AgentPullRequestsStayWithinTheLimitOfWorkInProgress {
    private import Shared::*;
    private import Traceability::*;

    requirement agentPullRequestsStayWithinTheLimitOfWorkInProgress {
        doc /* The flow check shall fail a pull request opened by an agent after the check landed on the default branch when the agents already hold, opened before it, a number of open pull requests of the repository equal to the limit of work in progress of the facts or above it; a pull request opened before the check landed is never failed by it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-the-queue-never-stalls"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Work in progress beyond a small limit turns every merge into conflicts for the others."; }
        frame CollidingWork::collidingWork;
        subject tools : Toolchain;
    }

    satisfy agentPullRequestsStayWithinTheLimitOfWorkInProgress by toolchain;

    verification def test_agent_pull_requests_stay_within_the_limit_of_work_in_progress {
        subject tools : Toolchain;
        objective { verify agentPullRequestsStayWithinTheLimitOfWorkInProgress; }
    }
}
