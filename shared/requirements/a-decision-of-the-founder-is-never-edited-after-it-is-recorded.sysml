package ADecisionOfTheFounderIsNeverEditedAfterItIsRecorded {
    private import Shared::*;
    private import Traceability::*;

    requirement aDecisionOfTheFounderIsNeverEditedAfterItIsRecorded {
        doc /* No agent shall edit a decision of the founder after it is recorded, except to add, dated, the founder's confirmation or correction of a reading, or to correct, dated, a citation whose target moved; a later decision supersedes it and names it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-nothing-left-to-memory"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A record that changes after the fact cannot prove what was decided."; status = RequirementStatus::proposed; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy aDecisionOfTheFounderIsNeverEditedAfterItIsRecorded by toolchain;

    verification def test_a_decision_of_the_founder_is_never_edited_after_it_is_recorded {
        subject tools : Toolchain;
        objective { verify aDecisionOfTheFounderIsNeverEditedAfterItIsRecorded; }
    }
}
