package ReleasePullRequestIsMergedOnlyByTheFounder {
    private import Shared::*;
    private import Traceability::*;

    requirement releasePullRequestIsMergedOnlyByTheFounder {
        doc /* A release pull request shall stay open until the founder merges it; no workflow
             * or agent merges it. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "Publishing is a one-way door."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy releasePullRequestIsMergedOnlyByTheFounder by toolchain;

    verification def test_release_pull_request_is_merged_only_by_the_founder {
        subject tools : Toolchain;
        objective { verify releasePullRequestIsMergedOnlyByTheFounder; }
    }
}
