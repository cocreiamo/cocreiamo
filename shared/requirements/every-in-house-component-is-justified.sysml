package EveryInHouseComponentIsJustified {
    private import Shared::*;
    private import Traceability::*;

    requirement everyInHouseComponentIsJustified {
        doc /* The list of in-house components shall hold an entry for
             * every typed command of a bin folder and every Worker,
             * shall hold no entry that points at nothing, and shall
             * hold no entry under review past its next check date, so
             * that nothing is built without the alternatives that
             * exist having been read and recorded. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Agents wrote in-house code where a maintained tool or a known pattern exists; the list makes each such choice recorded and dated."; }
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy everyInHouseComponentIsJustified by toolchain;

    verification def test_every_in_house_component_is_justified {
        subject tools : Toolchain;
        objective { verify everyInHouseComponentIsJustified; }
    }
}
