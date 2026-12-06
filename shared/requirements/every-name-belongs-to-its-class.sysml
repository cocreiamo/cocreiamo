package EveryNameBelongsToItsClass {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R29'> everyNameBelongsToItsClass {
        doc /* Every named thing that the files of the repository show shall
             * match the formula of its class, and the check reports a thing
             * that fits no class with what to do. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-naming-is-standardised-by-class-formulas"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "One formula per class makes every name predictable and checkable."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyNameBelongsToItsClass by toolchain;

    verification def test_R29_every_name_belongs_to_its_class {
        subject tools : Toolchain;
        objective { verify everyNameBelongsToItsClass; }
    }
}
