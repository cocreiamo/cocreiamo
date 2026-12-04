package ACellReadsOnlyThePlatformContract {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aCellReadsOnlyThePlatformContract {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* A cell shall take what it needs from outside itself only from
             * the platform contract module, and shall neither decrypt
             * the input file of another unit nor read the state of
             * another unit. */
        subject repo : Repository;
    }

    satisfy aCellReadsOnlyThePlatformContract by infrastructure.repository;

    verification def test_a_cell_reads_only_the_platform_contract {
        subject repo : Repository;
        objective { verify aCellReadsOnlyThePlatformContract; }
    }

    verification def test_no_unit_reads_the_inputs_of_another {
        subject repo : Repository;
        objective { verify aCellReadsOnlyThePlatformContract; }
    }

    verification def test_the_module_of_a_cell_takes_nothing_but_the_contract {
        subject repo : Repository;
        objective { verify aCellReadsOnlyThePlatformContract; }
    }
}
