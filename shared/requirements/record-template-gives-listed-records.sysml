package RecordTemplateGivesListedRecords {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R14'> recordTemplateGivesListedRecords {
        doc /* The decision-record template shall give records that the
             * record tool lists, with their number and title. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The record tool lists records by number and title."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy recordTemplateGivesListedRecords by toolchain;

    verification def test_R14_record_template_gives_listed_records {
        subject tools : Toolchain;
        objective { verify recordTemplateGivesListedRecords; }
    }
}
