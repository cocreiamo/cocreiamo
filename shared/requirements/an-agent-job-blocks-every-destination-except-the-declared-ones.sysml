package AnAgentJobBlocksEveryDestinationExceptTheDeclaredOnes {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobBlocksEveryDestinationExceptTheDeclaredOnes {
        doc /* The job of an agent workflow shall run with an egress policy of
             * block and a list of destinations that holds only the model
             * service, the forge and the package registries. */
        frame StolenCredential::stolenCredential;
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::quality; rationale = "A manipulated agent cannot send data to a destination nobody declared."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute destinationIsNotListed : ScalarValues::Boolean;
        attribute connectionIsBlockedAndReported : ScalarValues::Boolean;
        require constraint edgeDestinationIsNotListed { destinationIsNotListed implies connectionIsBlockedAndReported }
        attribute registryIsNeededByANewDependency : ScalarValues::Boolean;
        attribute listChangesByAConfigurationChange : ScalarValues::Boolean;
        require constraint edgeRegistryIsNeededByANewDependency { registryIsNeededByANewDependency implies listChangesByAConfigurationChange }
        attribute policyIsStillAudit : ScalarValues::Boolean;
        attribute workflowIsRefusedForTheAgentJob : ScalarValues::Boolean;
        require constraint edgePolicyIsStillAudit { policyIsStillAudit implies workflowIsRefusedForTheAgentJob }
    }

    satisfy anAgentJobBlocksEveryDestinationExceptTheDeclaredOnes by toolchain;

    verification def test_an_agent_job_blocks_every_destination_except_the_declared_ones {
        subject tools : Toolchain;
        objective { verify anAgentJobBlocksEveryDestinationExceptTheDeclaredOnes; }
    }
}
