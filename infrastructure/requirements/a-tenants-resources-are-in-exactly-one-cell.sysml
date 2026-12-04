package ATenantsResourcesAreInExactlyOneCell {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aTenantsResourcesAreInExactlyOneCell {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* Every resource of a tenant shall be in the state of exactly
             * one cell, the cell named by the tenant's codename. */
        subject repo : Repository;
    }

    satisfy aTenantsResourcesAreInExactlyOneCell by infrastructure.repository;

    verification def test_a_tenants_resources_are_in_exactly_one_cell {
        subject repo : Repository;
        objective { verify aTenantsResourcesAreInExactlyOneCell; }
    }
}
