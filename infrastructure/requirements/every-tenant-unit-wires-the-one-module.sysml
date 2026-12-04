package EveryTenantUnitWiresTheOneModule {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyTenantUnitWiresTheOneModule {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* Every tenant unit shall wire the one tenant module, give it
             * exactly its variables and import exactly the resources that the
             * module declares. */
        subject repo : Repository;
    }

    satisfy everyTenantUnitWiresTheOneModule by infrastructure.repository;

    verification def test_every_tenant_unit_wires_the_one_module {
        subject repo : Repository;
        objective { verify everyTenantUnitWiresTheOneModule; }
    }

    verification def test_every_tenant_unit_wires_the_one_module_tenant_units_exist {
        subject repo : Repository;
        objective { verify everyTenantUnitWiresTheOneModule; }
    }

    verification def test_every_tenant_unit_wires_the_one_module_imports {
        subject repo : Repository;
        objective { verify everyTenantUnitWiresTheOneModule; }
    }
}
