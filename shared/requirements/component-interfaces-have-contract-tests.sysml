package ComponentInterfacesHaveContractTests {
    private import Shared::*;
    private import Traceability::*;

    requirement componentInterfacesHaveContractTests {
        doc /* Every interface that one component offers to another shall have a contract test
             * that the provider runs, which fails on a change that narrows the interface
             * unless the contraction is declared. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "A component never breaks another that relies on an interface not yet released."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy componentInterfacesHaveContractTests by toolchain;

    verification def test_component_interfaces_have_contract_tests {
        subject tools : Toolchain;
        objective { verify componentInterfacesHaveContractTests; }
    }
}
