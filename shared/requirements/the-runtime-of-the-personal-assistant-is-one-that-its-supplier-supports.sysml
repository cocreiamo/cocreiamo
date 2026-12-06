package TheRuntimeOfThePersonalAssistantIsOneThatItsSupplierSupports {
    private import Shared::*;
    private import Traceability::*;

    requirement theRuntimeOfThePersonalAssistantIsOneThatItsSupplierSupports {
        doc /* The personal assistant of the founder shall run on a runtime that its supplier still supports. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo"; }
        @Characteristics { type = RequirementType::quality; rationale = "An unsupported runtime receives no repair of its defects."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : PersonalAssistant;
    }

    satisfy theRuntimeOfThePersonalAssistantIsOneThatItsSupplierSupports by assistant;

    verification def test_the_runtime_of_the_personal_assistant_is_one_that_its_supplier_supports {
        subject tools : PersonalAssistant;
        objective { verify theRuntimeOfThePersonalAssistantIsOneThatItsSupplierSupports; }
    }
}
