package TheMonthlyReviewIsPreparedByAScheduledJob {
    private import Traceability::*;
    private import Structure::*;

    requirement theMonthlyReviewIsPreparedByAScheduledJob {
        doc /* A scheduled job shall prepare each month a review of the processes and of the risks that holds the measures, the open risks, the gaps and the changes of the month, for the copilot to bring to the founder in chat. */
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder reviews processes and risks without asking for the state, and a job that gathers what the repository already holds leaves them only the judging."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;        subject organization : Organization;
    }

    verification def inspection_the_monthly_review_is_prepared_by_a_scheduled_job {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify theMonthlyReviewIsPreparedByAScheduledJob; }
    }
}
