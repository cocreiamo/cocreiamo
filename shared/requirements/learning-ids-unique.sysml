package LearningIdsUnique {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R18'> learningIdsUnique {
        doc /* Every learning shall have an id equal to its file name, with
             * no id shared by two learnings. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-nothing-left-to-memory"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A learning is cited by its id, so the id must name one file."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy learningIdsUnique by toolchain;

    verification def test_R18_learning_ids_unique {
        subject tools : Toolchain;
        objective { verify learningIdsUnique; }
    }
}
