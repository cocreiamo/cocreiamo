package EveryDeclaredThingHasAnEntryInTheCatalog {
    private import Shared::*;
    private import Traceability::*;

    requirement everyDeclaredThingHasAnEntryInTheCatalog {
        doc /* The checks shall fail when the generated files of the catalog differ from what the
             * generator writes, when a type of OpenTofu resource declared in infrastructure is
             * classified neither as an entity of the catalog nor as a detail of one, and when a
             * descriptor written by hand names a system that the facts do not declare or an owner
             * that is no team of the organization. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-12-the-catalog-describes-everything-from-the-first-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A catalog that omits a thing, or names an owner nobody is, is not trusted and is no longer read."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyDeclaredThingHasAnEntryInTheCatalog by toolchain;

    verification def test_every_declared_thing_has_an_entry_in_the_catalog {
        subject tools : Toolchain;
        objective { verify everyDeclaredThingHasAnEntryInTheCatalog; }
    }
}
