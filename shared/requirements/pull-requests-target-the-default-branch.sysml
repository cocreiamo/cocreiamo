package PullRequestsTargetTheDefaultBranch {
    private import Shared::*;
    private import Traceability::*;

    requirement pullRequestsTargetTheDefaultBranch {
        doc /* The flow check shall fail a pull request whose base is not the default branch. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-the-queue-never-stalls"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A stack of pull requests lands twice and conflicts with every merge."; }
        frame CollidingWork::collidingWork;
        subject tools : Toolchain;
    }

    satisfy pullRequestsTargetTheDefaultBranch by toolchain;

    verification def test_pull_requests_target_the_default_branch {
        subject tools : Toolchain;
        objective { verify pullRequestsTargetTheDefaultBranch; }
    }
}
