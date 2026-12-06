package OneWayDoorsListWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R25'> oneWayDoorsListWellFormed {
        doc /* The list of one-way doors shall have every kind of
             * action that needs the founder, each with its reason, valid
             * patterns that catch its example, and what to do instead. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The session hook reads the list of one-way doors to refuse commands."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy oneWayDoorsListWellFormed by toolchain;

    verification def test_R25_one_way_doors_list_well_formed {
        subject tools : Toolchain;
        objective { verify oneWayDoorsListWellFormed; }
    }
}
