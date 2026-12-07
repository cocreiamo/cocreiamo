package AnAgentJobReachesOnlyTheDeclaredDestinations {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobReachesOnlyTheDeclaredDestinations {
        doc /* The job of an agent workflow shall reach only the model service,
             * the forge and the package registries, listed in one file of the
             * repository. */
        frame StolenCredential::stolenCredential;
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::quality; rationale = "A manipulated agent cannot send data to a destination nobody declared."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy anAgentJobReachesOnlyTheDeclaredDestinations by toolchain;

    verification def test_an_agent_job_reaches_only_the_declared_destinations {
        subject tools : Toolchain;
        objective { verify anAgentJobReachesOnlyTheDeclaredDestinations; }
    }
}
