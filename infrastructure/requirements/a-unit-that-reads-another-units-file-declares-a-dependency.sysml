package AUnitThatReadsAnotherUnitsFileDeclaresADependency {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aUnitThatReadsAnotherUnitsFileDeclaresADependency {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"; }
        doc /* Every unit that reads a file of another unit shall declare a
             * dependency block on that unit, so that the graph of the units
             * shows every value one unit takes from another. */
        subject repo : Repository;
    }

    satisfy aUnitThatReadsAnotherUnitsFileDeclaresADependency by infrastructure.repository;

    verification def test_a_unit_that_reads_another_units_file_declares_a_dependency {
        subject repo : Repository;
        objective { verify aUnitThatReadsAnotherUnitsFileDeclaresADependency; }
    }
}
