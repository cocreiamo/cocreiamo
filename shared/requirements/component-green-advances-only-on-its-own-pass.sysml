package ComponentGreenAdvancesOnlyOnItsOwnPass {
    private import Shared::*;
    private import Traceability::*;

    requirement componentGreenAdvancesOnlyOnItsOwnPass {
        doc /* The green ref of a component, green/<folder>, shall advance only when a target of that
             * component, or of a component it depends on, is affected by the push as the build graph
             * declares it, and only to a commit of main on which the tests of that component and of
             * every component it depends on passed; a red run leaves it at the last commit that
             * passed. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "A fragile component does not stop the release of the others, and nothing is released from a commit that failed."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy componentGreenAdvancesOnlyOnItsOwnPass by toolchain;

    verification def test_component_green_advances_only_on_its_own_pass {
        subject tools : Toolchain;
        objective { verify componentGreenAdvancesOnlyOnItsOwnPass; }
    }

    verification def test_component_green_advances_only_on_its_own_pass_red_check {
        subject tools : Toolchain;
        objective { verify componentGreenAdvancesOnlyOnItsOwnPass; }
    }

    verification def test_component_green_advances_only_on_its_own_pass_no_test {
        subject tools : Toolchain;
        objective { verify componentGreenAdvancesOnlyOnItsOwnPass; }
    }

    verification def test_component_green_advances_only_on_its_own_pass_new_ref {
        subject tools : Toolchain;
        objective { verify componentGreenAdvancesOnlyOnItsOwnPass; }
    }

    verification def test_component_green_advances_only_on_its_own_pass_existing_ref_without_force {
        subject tools : Toolchain;
        objective { verify componentGreenAdvancesOnlyOnItsOwnPass; }
    }
}
