package NoCellDependsOnAnotherCell {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement noCellDependsOnAnotherCell {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* No cell shall declare a dependency or a dependencies entry
             * on another cell. */
        subject repo : Repository;
    }

    satisfy noCellDependsOnAnotherCell by infrastructure.repository;

    verification def test_no_cell_depends_on_another_cell {
        subject repo : Repository;
        objective { verify noCellDependsOnAnotherCell; }
    }
}
