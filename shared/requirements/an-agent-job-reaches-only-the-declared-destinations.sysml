package AnAgentJobReachesOnlyTheDeclaredDestinations {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobReachesOnlyTheDeclaredDestinations {
        doc /* The job of an agent workflow shall declare as its destinations
             * only the model service, the forge and the package registries. */
        frame StolenCredential::stolenCredential;
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::review; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::quality; rationale = "A manipulated agent cannot send data to a destination nobody declared."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy anAgentJobReachesOnlyTheDeclaredDestinations by toolchain;

    verification def test_an_agent_job_reaches_only_the_declared_destinations {
        subject tools : Toolchain;
        objective { verify anAgentJobReachesOnlyTheDeclaredDestinations; }
    }
}
