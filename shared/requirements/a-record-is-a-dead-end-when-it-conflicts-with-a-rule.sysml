package ARecordIsADeadEndWhenItConflictsWithARule {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordIsADeadEndWhenItConflictsWithARule {
        doc /* The planning step shall stop a record as a dead end and return
             * it to the founder with its signal when the record conflicts with
             * a rule of the repository. */
        frame UnstoppableAgent::unstoppableAgent;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A record that asks for what a rule forbids must come to the founder, not be worked around."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordIsADeadEndWhenItConflictsWithARule by toolchain;

    verification def test_a_record_is_a_dead_end_when_it_conflicts_with_a_rule {
        subject tools : Toolchain;
        objective { verify aRecordIsADeadEndWhenItConflictsWithARule; }
    }
}
