package EveryPullRequestIsQueuedByDefaultUnlessHeld {
    private import Shared::*;
    private import Traceability::*;

    requirement everyPullRequestIsQueuedByDefaultUnlessHeld {
        doc /* A job that enables auto-merge shall run only for a pull
             * request that is not a draft, comes from this repository, is not
             * the update bot's and carries no label hold, so that a pull
             * request enters the merge queue without anyone switching it on,
             * and a person can always keep one out. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-github-native-merge-queue-is-the-default"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A pull request that waits for a hand switching auto-merge on is forgotten; one from a fork or of the update bot's one-way-door group must never merge by itself."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy everyPullRequestIsQueuedByDefaultUnlessHeld by toolchain;

    verification def test_every_pull_request_is_queued_by_default_unless_held {
        subject tools : Toolchain;
        objective { verify everyPullRequestIsQueuedByDefaultUnlessHeld; }
    }
}
