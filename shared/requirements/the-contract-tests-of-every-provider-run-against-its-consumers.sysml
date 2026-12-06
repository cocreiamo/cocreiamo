package TheContractTestsOfEveryProviderRunAgainstItsConsumers {
    private import Shared::*;
    private import Traceability::*;

    requirement theContractTestsOfEveryProviderRunAgainstItsConsumers {
        doc /* The scheduled run shall execute, for every interface that has a consumer, the
             * command that runs the provider's contract test and fail naming the
             * interface whose test failed. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"; }
        @Characteristics { type = RequirementType::quality; rationale = "A consumer changes in its own folder; only a run across folders sees that the provider no longer satisfies it."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theContractTestsOfEveryProviderRunAgainstItsConsumers by toolchain;

    verification def test_the_contract_tests_of_every_provider_run_against_its_consumers {
        subject tools : Toolchain;
        objective { verify theContractTestsOfEveryProviderRunAgainstItsConsumers; }
    }
}
