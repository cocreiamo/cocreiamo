package EveryResourceTypeOfTheCodeIsClassifiedOnce {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyResourceTypeOfTheCodeIsClassifiedOnce {
        doc /* The lists of reversible types and of doors shall together name
             * every resource type that the code declares, each once. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A type in no list would be unknown to the classifier, and a type in two would be ambiguous."; }
        subject repo : Repository;
    }

    satisfy everyResourceTypeOfTheCodeIsClassifiedOnce by infrastructure.repository;

    verification def test_every_resource_type_of_the_code_is_classified_once {
        subject repo : Repository;
        objective { verify everyResourceTypeOfTheCodeIsClassifiedOnce; }
    }
}
