package AMigrationStepDestroysNothing {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aMigrationStepDestroysNothing {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* The plan of a step that moves a tenant to its cell shall hold
             * no destroy and no replace, except the rotation of the
             * publish token that the founder approved for that plan, and
             * what an old unit forgets shall go to the founder, never to
             * the approval of the pipeline. */
        subject repo : Repository;
    }

    satisfy aMigrationStepDestroysNothing by infrastructure.repository;

    verification def test_a_migration_step_destroys_nothing {
        subject repo : Repository;
        objective { verify aMigrationStepDestroysNothing; }
    }

    verification def test_a_forgotten_object_goes_to_the_maintainer {
        subject repo : Repository;
        objective { verify aMigrationStepDestroysNothing; }
    }

    verification def test_a_failed_cell_does_not_stop_the_others {
        subject repo : Repository;
        objective { verify aMigrationStepDestroysNothing; }
    }
}
