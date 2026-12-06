package CommentsHoldNoDeadCodeOrUnownedTodo {
    private import Shared::*;
    private import Traceability::*;

    requirement commentsHoldNoDeadCodeOrUnownedTodo {
        doc /* No comment of a file of the repository shall be code that was
             * commented out, or a to-do without the id of the task or issue
             * that holds it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-comments-say-only-what-the-code-cannot"; }
        @Characteristics { type = RequirementType::quality; rationale = "A comment says what the code cannot; dead code and orphan to-dos mislead readers."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy commentsHoldNoDeadCodeOrUnownedTodo by toolchain;

    verification def test_comments_hold_no_dead_code_or_unowned_todo {
        subject tools : Toolchain;
        objective { verify commentsHoldNoDeadCodeOrUnownedTodo; }
    }
}
