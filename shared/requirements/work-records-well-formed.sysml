package WorkRecordsWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement workRecordsWellFormed {
        doc /* Every work record shall have a name of the form date and slug, the
             * required front matter with a known type and state, an assignee
             * exactly when it is in progress, and its Description and Log
             * sections, and a problem report its Evidence. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Tools read the front matter of work records."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy workRecordsWellFormed by toolchain;

    verification def test_work_records_well_formed {
        subject tools : Toolchain;
        objective { verify workRecordsWellFormed; }
    }
}
