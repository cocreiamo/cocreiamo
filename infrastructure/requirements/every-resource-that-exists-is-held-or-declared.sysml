package EveryResourceThatExistsIsHeldOrDeclared {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyResourceThatExistsIsHeldOrDeclared {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0010"; }
        doc /* At least once a day every resource that the inventory of a
             * platform the organization owns lists shall be held by the
             * state of a unit, declared in the register of what is
             * configured by hand, or be of a kind declared as made by the
             * platform itself, with its reason; any other resource shall
             * fail the check and be reported without showing its name.
             * The comparison starts from what exists, not from the code,
             * so a resource the code never knew is found. On Google Cloud
             * every resource of the organization is read; on the other
             * platforms only the kinds the check lists are read, and a
             * kind not listed is not seen. */
        subject pipe : Pipeline;
    }

    satisfy everyResourceThatExistsIsHeldOrDeclared by infrastructure.pipeline;

    verification def test_every_resource_that_exists_is_held_or_declared {
        subject sys : System;
        objective { verify everyResourceThatExistsIsHeldOrDeclared; }
    }
}
