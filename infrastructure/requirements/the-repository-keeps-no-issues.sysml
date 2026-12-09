package TheRepositoryKeepsNoIssues {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRepositoryKeepsNoIssues {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        doc /* The platform shall keep no issue on this repository: its declared
             * settings shall turn issues off, and no workflow or task shall
             * open or comment on an issue, call an interface of issues, hold a
             * right to an issue other than reading, or keep a dashboard of
             * one. A token may read issues when the tool it is minted for
             * needs it to run, as that tool documents: the dependency tool's
             * repository query asks for issues. The check reads the declared
             * rights and the calls written in workflows and tasks; what a
             * tool does with a read right is for the reviewer. What is still to decide, verify or do
             * shall be a work record. */
        subject repo : Repository;
    }

    satisfy theRepositoryKeepsNoIssues by infrastructure.repository;

    verification def test_the_repository_keeps_no_issues {
        subject repo : Repository;
        objective { verify theRepositoryKeepsNoIssues; }
    }
}
