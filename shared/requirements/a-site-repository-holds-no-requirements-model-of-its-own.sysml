package ASiteRepositoryHoldsNoRequirementsModelOfItsOwn {
    private import Shared::*;
    private import Traceability::*;

    requirement aSiteRepositoryHoldsNoRequirementsModelOfItsOwn {
        doc /* A site repository shall hold no requirements model of its own, because the requirements that every site meets are checked by the shared workflow. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Two models of one requirement drift apart and disagree."; status = RequirementStatus::proposed; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy aSiteRepositoryHoldsNoRequirementsModelOfItsOwn by toolchain;

    verification def test_a_site_repository_holds_no_requirements_model_of_its_own {
        subject tools : Toolchain;
        objective { verify aSiteRepositoryHoldsNoRequirementsModelOfItsOwn; }
    }
}
