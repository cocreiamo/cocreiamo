package ACellIsTheTemplatePlusItsInputs {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aCellIsTheTemplatePlusItsInputs {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* Every cell directory shall consist of the same terragrunt.hcl
             * as the template, naming the template module, and of its own
             * inputs file; a tenant's difference shall be an input. */
        subject repo : Repository;
    }

    satisfy aCellIsTheTemplatePlusItsInputs by infrastructure.repository;

    verification def test_a_cell_is_the_template_plus_its_inputs {
        subject repo : Repository;
        objective { verify aCellIsTheTemplatePlusItsInputs; }
    }

    verification def test_every_cell_has_its_inputs {
        subject repo : Repository;
        objective { verify aCellIsTheTemplatePlusItsInputs; }
    }
}
