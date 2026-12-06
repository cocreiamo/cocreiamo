package RecurrencesAreCountedPerClass {
    private import Shared::*;
    private import Traceability::*;

    requirement recurrencesAreCountedPerClass {
        doc /* At the close of each wave the reviewer shall count the
             * recurrences after the date of each rule per class of learning
             * and list each rule whose class recurred. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-waves-and-batches"; }
        @Characteristics { type = RequirementType::functional; rationale = "A rule whose class keeps recurring is not working."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy recurrencesAreCountedPerClass by toolchain;

    verification def test_recurrences_are_counted_per_class {
        subject tools : Toolchain;
        objective { verify recurrencesAreCountedPerClass; }
    }
}
