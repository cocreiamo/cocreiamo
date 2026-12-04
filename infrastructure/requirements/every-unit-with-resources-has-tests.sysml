package EveryUnitWithResourcesHasTests {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyUnitWithResourcesHasTests {
        doc /* Every unit that declares resources shall have tests, or wire a
             * module that has them. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A unit with resources and no test changes the platform unchecked."; }
        subject repo : Repository;
    }

    satisfy everyUnitWithResourcesHasTests by infrastructure.repository;

    verification def test_every_unit_with_resources_has_tests {
        subject repo : Repository;
        objective { verify everyUnitWithResourcesHasTests; }
    }
}
