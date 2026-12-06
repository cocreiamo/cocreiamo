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
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute recordIsOnABranchNotMerged : ScalarValues::Boolean;
        attribute noAgentStarts : ScalarValues::Boolean;
        require constraint edgeRecordIsOnABranchNotMerged { recordIsOnABranchNotMerged implies noAgentStarts }
        attribute recordHoldsAnInstructionAimedAtTheAgentRuntime : ScalarValues::Boolean;
        attribute runIsJudgedByTheSameChecks : ScalarValues::Boolean;
        require constraint edgeRecordHoldsAnInstructionAimedAtTheAgentRuntime { recordHoldsAnInstructionAimedAtTheAgentRuntime implies runIsJudgedByTheSameChecks }
        attribute dependencyHoldsHiddenInstructions : ScalarValues::Boolean;
        attribute attackCaseSuiteRefusesIt : ScalarValues::Boolean;
        require constraint edgeDependencyHoldsHiddenInstructions { dependencyHoldsHiddenInstructions implies attackCaseSuiteRefusesIt }
    }

    satisfy anAgentInstructionComesOnlyFromARecordOnTheDefaultBranch by toolchain;

    verification def test_an_agent_instruction_comes_only_from_a_record_on_the_default_branch {
        subject tools : Toolchain;
        objective { verify anAgentInstructionComesOnlyFromARecordOnTheDefaultBranch; }
    }
}
