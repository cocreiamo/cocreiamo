package WhatIsNotRecognisedIsADoor {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement whatIsNotRecognisedIsADoor {
        doc /* A resource type that is in no list, an unknown action and a move
             * of a resource shall each need the maintainer. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A change the classifier does not know must stop at a person, never pass as safe."; }
        subject repo : Repository;
    }

    satisfy whatIsNotRecognisedIsADoor by infrastructure.repository;

    verification def test_what_is_not_recognised_is_a_door {
        subject repo : Repository;
        objective { verify whatIsNotRecognisedIsADoor; }
    }
}
