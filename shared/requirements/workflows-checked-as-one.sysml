package WorkflowsCheckedAsOne {
    private import Shared::*;
    private import Traceability::*;

    requirement workflowsCheckedAsOne {
        doc /* The static analysis of the workflows, with the actionlint and
             * zizmor tools at exact versions of the lock file, and the
             * guard checks of the workflows shall run as one task that the
             * root check task of the monorepo runs, and the root job of the
             * workflow of the checks runs that check too. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::functional; rationale = "One task keeps the workflow checks from drifting apart."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy workflowsCheckedAsOne by toolchain;

    verification def test_workflows_checked_as_one {
        subject tools : Toolchain;
        objective { verify workflowsCheckedAsOne; }
    }
}
