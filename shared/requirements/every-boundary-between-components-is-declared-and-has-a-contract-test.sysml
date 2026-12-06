package EveryBoundaryBetweenComponentsIsDeclaredAndHasAContractTest {
    private import Shared::*;
    private import Traceability::*;

    requirement everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest {
        doc /* The checks shall fail when a component has no descriptor of its interfaces, when a
             * consumed or depended-on interface names no declared provider, or when a declared
             * interface names no contract test that exists. The check discovers the components
             * from the monorepo configuration; it does not prove that a contract test covers the
             * whole interface, which a reviewer reads. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An interface nobody declared is changed by one side without the other knowing."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest by toolchain;

    verification def test_every_boundary_between_components_is_declared_and_has_a_contract_test {
        subject tools : Toolchain;
        objective { verify everyBoundaryBetweenComponentsIsDeclaredAndHasAContractTest; }
    }
}
