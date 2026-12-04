package AChangeToOneTenantPlansOnlyItsCell {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aChangeToOneTenantPlansOnlyItsCell {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* A pull request that changes only one tenant's inputs shall
             * select the plan of that cell and of no other unit. */
        subject repo : Repository;
    }

    satisfy aChangeToOneTenantPlansOnlyItsCell by infrastructure.repository;

    verification def test_a_change_to_one_tenant_plans_only_its_cell {
        subject repo : Repository;
        objective { verify aChangeToOneTenantPlansOnlyItsCell; }
    }

    verification def test_a_change_to_the_template_plans_every_cell {
        subject repo : Repository;
        objective { verify aChangeToOneTenantPlansOnlyItsCell; }
    }
}
