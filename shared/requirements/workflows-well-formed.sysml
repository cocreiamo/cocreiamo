package WorkflowsWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R8'> workflowsWellFormed {
        doc /* Every workflow shall pass static analysis of its syntax,
             * expressions and references. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "Syntax and reference faults fail only when the workflow runs."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy workflowsWellFormed by toolchain;

    verification def test_R8_workflows_well_formed {
        subject tools : Toolchain;
        objective { verify workflowsWellFormed; }
    }
}
