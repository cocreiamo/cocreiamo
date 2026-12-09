package TaskEndsWithARecordOfWhatHappened {
    private import Traceability::*;
    private import Structure::*;

    requirement taskEndsWithARecordOfWhatHappened {
        doc /* At the end of a task an agent instance shall write a record that states the goal, the outcome, the time, the rework, the review findings, the denials, the surprises and what would have avoided the error. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "What an instance learns must survive in git, and the founder split the former single requirement in two on 2026-12-06."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject organization : Organization;
    }

    verification def inspection_task_ends_with_a_record_of_what_happened {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify taskEndsWithARecordOfWhatHappened; }
    }
}
