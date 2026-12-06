package WorkersFollowTheDeclaredCapacity {
    private import Shared::*;
    private import Traceability::*;

    requirement workersFollowTheDeclaredCapacity {
        doc /* A parallel run of the tests shall start no more workers
             * than the number held by this requirement, the capacity
             * declared for the machine class, and never a number taken
             * from the processor count of the machine that runs it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-parallelism-audit-fixes-are-approved"; }
        @Characteristics { type = RequirementType::quality; rationale = "The workers come from the declared capacity of the machine class, not from the processor count (running-tests, rule 5)."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
        // The hosted runner of a public repository has 4 vCPU.
        attribute maxTestWorkers : ScalarValues::Integer = 4;
    }

    satisfy workersFollowTheDeclaredCapacity by toolchain;

    verification def test_workers_follow_the_declared_capacity {
        subject tools : Toolchain;
        objective { verify workersFollowTheDeclaredCapacity; }
    }
}
