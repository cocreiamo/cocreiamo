package TheMigrationsAreAppliedBeforeTheCodeThatNeedsThem {
    private import Shared::*;
    private import Traceability::*;

    requirement theMigrationsAreAppliedBeforeTheCodeThatNeedsThem {
        doc /* The deploy of the status Worker shall apply the migrations of
             * its database before it deploys the code, and stop when a
             * migration fails. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Code deployed before its migration reads a database that does not yet have its tables."; }
        subject tools : Toolchain;
    }

    satisfy theMigrationsAreAppliedBeforeTheCodeThatNeedsThem by toolchain;

    verification def test_the_migrations_are_applied_before_the_code_that_needs_them {
        subject tools : Toolchain;
        objective { verify theMigrationsAreAppliedBeforeTheCodeThatNeedsThem; }
    }

    verification def test_the_migrations_are_applied_before_the_code_that_needs_them_failed_migration_stops_the_deploy {
        subject tools : Toolchain;
        objective { verify theMigrationsAreAppliedBeforeTheCodeThatNeedsThem; }
    }
}
