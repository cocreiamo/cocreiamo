package WhatCannotBeReadIsADoor {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement whatCannotBeReadIsADoor {
        doc /* A plan that cannot be read shall need the maintainer. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A plan that nobody could read cannot be called safe."; }
        subject repo : Repository;
    }

    satisfy whatCannotBeReadIsADoor by infrastructure.repository;

    verification def test_what_cannot_be_read_is_a_door {
        subject repo : Repository;
        objective { verify whatCannotBeReadIsADoor; }
    }
}
