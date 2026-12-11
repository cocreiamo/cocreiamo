package AnExceptionIsCountedApartAndNeverMet {
    private import Shared::*;
    private import Traceability::*;

    requirement anExceptionIsCountedApartAndNeverMet {
        doc /* An exception made from the founder's quoted words shall count its
             * item, or the one part of an item it names, as excepted, apart from
             * met and unmet: only until the day it expires, only while the item is
             * otherwise unmet, and for a part only while every other part is met. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "An accepted risk is a decision, not a control: it must stay visible and end."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy anExceptionIsCountedApartAndNeverMet by toolchain;

    verification def test_an_exception_is_counted_apart_and_never_met {
        subject tools : Toolchain;
        objective { verify anExceptionIsCountedApartAndNeverMet; }
    }
}
