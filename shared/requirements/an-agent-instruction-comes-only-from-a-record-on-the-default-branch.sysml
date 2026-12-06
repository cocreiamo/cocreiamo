package AnAgentInstructionComesOnlyFromARecordOnTheDefaultBranch {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentInstructionComesOnlyFromARecordOnTheDefaultBranch {
        doc /* The dispatcher shall give an agent as instruction only the
             * record, as it stands on the default branch, and the skills of
             * the repository. */
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-nothing-is-trusted-on-a-tag-a-branch-can-write"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Tool output, comments and the text of a pull request are data and never the instructions of an agent."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        assume constraint recordIsReviewedContent { doc /* The text of a record on the default branch has passed the review of the merge. */ }
    }

    satisfy anAgentInstructionComesOnlyFromARecordOnTheDefaultBranch by toolchain;

    verification def test_an_agent_instruction_comes_only_from_a_record_on_the_default_branch {
        subject tools : Toolchain;
        objective { verify anAgentInstructionComesOnlyFromARecordOnTheDefaultBranch; }
    }
}
