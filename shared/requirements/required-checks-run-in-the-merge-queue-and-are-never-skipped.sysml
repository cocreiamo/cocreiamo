package RequiredChecksRunInTheMergeQueueAndAreNeverSkipped {
    private import Shared::*;
    private import Traceability::*;

    requirement requiredChecksRunInTheMergeQueueAndAreNeverSkipped {
        doc /* A workflow that provides a required check shall also run for
             * the merge queue, with no job of a required check skipped. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-github-native-merge-queue-is-the-default"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A required check that is skipped passes a change that was never checked."; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        assume constraint aSkippedRequiredCheckCountsAsPassed { doc /* The hosting platform counts a skipped job of a required check as passed. */ }
        subject tools : Toolchain;
    }

    satisfy requiredChecksRunInTheMergeQueueAndAreNeverSkipped by toolchain;

    verification def test_required_checks_run_in_the_merge_queue_and_are_never_skipped {
        subject tools : Toolchain;
        objective { verify requiredChecksRunInTheMergeQueueAndAreNeverSkipped; }
    }
}
