package WorkflowsCancelOnlySupersededCheckRuns {
    private import Shared::*;
    private import Traceability::*;

    requirement workflowsCancelOnlySupersededCheckRuns {
        doc /* A workflow of the commit or review moment shall cancel the run that a newer
             * push supersedes, while a workflow that releases, applies, mirrors or
             * synchronises never cancels a run in progress. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "Checks do not waste runners, and a cancelled release never leaves a registry or a branch half changed."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        assume constraint aNewRunCancelsTheRunOfItsConcurrencyGroup { doc /* The hosting platform cancels the run in progress of a concurrency group when a newer run of the group starts. */ }
        subject tools : Toolchain;
    }

    satisfy workflowsCancelOnlySupersededCheckRuns by toolchain;

    verification def test_workflows_cancel_only_superseded_check_runs {
        subject tools : Toolchain;
        objective { verify workflowsCancelOnlySupersededCheckRuns; }
    }
}
