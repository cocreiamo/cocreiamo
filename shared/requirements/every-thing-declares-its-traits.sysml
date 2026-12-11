package EveryThingDeclaresItsTraits {
    private import Shared::*;
    private import Traceability::*;

    requirement everyThingDeclaresItsTraits {
        doc /* Every client project, product and internal tool shall declare its facts and at least one trait, every preset and trait it names shall exist, and every trait it removes shall name a decision record that exists, so that what applies to it is computed and never picked by hand. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A thing with no traits has no obligations computed for it, and nobody notices what applies."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy everyThingDeclaresItsTraits by toolchain;

    verification def test_every_thing_declares_its_traits {
        subject tools : Toolchain;
        objective { verify everyThingDeclaresItsTraits; }
    }
}
