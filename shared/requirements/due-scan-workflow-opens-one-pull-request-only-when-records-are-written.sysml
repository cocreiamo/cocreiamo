package DueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten {
    private import Shared::*;
    private import Traceability::*;

    requirement dueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten {
        doc /* The due scan workflow shall open or update one pull request that adds the
             * records it wrote and the day of the flow series, and nothing else, committed
             * through the API so that the commit is signed, and it opens none, commits none and comments nowhere when it wrote nothing new. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "People need one place to look, and no noise when nothing is due."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy dueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten by toolchain;

    verification def test_due_scan_workflow_opens_one_pull_request_only_when_records_are_written {
        subject tools : Toolchain;
        objective { verify dueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten; }
    }
}
