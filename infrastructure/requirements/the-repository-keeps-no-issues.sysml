package TheRepositoryKeepsNoIssues {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRepositoryKeepsNoIssues {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        doc /* The platform shall keep no issue on this repository: its declared
             * settings shall turn issues off, and no workflow or task shall
             * open, read or comment on an issue, hold a right to write one, or
             * keep a dashboard of one. What is still to decide, verify or do
             * shall be a work record. */
        subject repo : Repository;
    }

    satisfy theRepositoryKeepsNoIssues by infrastructure.repository;

    verification def test_the_repository_keeps_no_issues {
        subject repo : Repository;
        objective { verify theRepositoryKeepsNoIssues; }
    }
}
