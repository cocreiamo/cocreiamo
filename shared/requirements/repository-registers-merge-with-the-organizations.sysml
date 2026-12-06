package RepositoryRegistersMergeWithTheOrganizations {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R30'> repositoryRegistersMergeWithTheOrganizations {
        doc /* The classes of a repository shall extend those of the
             * organization without loosening any of them: a repository may
             * only add classes of its own and a dated legacy form, and the
             * check refuses a class of its own with no member. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-naming-is-standardised-by-class-formulas"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A repository must not loosen the organization's classes of names."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy repositoryRegistersMergeWithTheOrganizations by toolchain;

    verification def test_R30_repository_registers_merge_with_the_organizations {
        subject tools : Toolchain;
        objective { verify repositoryRegistersMergeWithTheOrganizations; }
    }
}
