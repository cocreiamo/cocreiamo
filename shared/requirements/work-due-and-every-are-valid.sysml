package WorkDueAndEveryAreValid {
    private import Shared::*;
    private import Traceability::*;

    requirement workDueAndEveryAreValid {
        doc /* The work check shall fail a work record that carries a due that is not a date, an
             * every that is neither an ISO 8601 duration nor a simple form such as 3 months, or an
             * every without a due. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "A malformed date would make the due scan skip a duty without saying so."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy workDueAndEveryAreValid by toolchain;

    verification def test_work_due_and_every_are_valid {
        subject tools : Toolchain;
        objective { verify workDueAndEveryAreValid; }
    }
}
