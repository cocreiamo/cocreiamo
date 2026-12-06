package RecordsAreMarkdownInGit {
    private import Traceability::*;
    private import Structure::*;

    requirement recordsAreMarkdownInGit {
        doc /* Every record of the organization (decisions, work, learnings, postmortems and the memory of an agent) shall be a markdown file in git, with any tool that shows or changes records acting as an adapter over those files. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-records-are-markdown-in-git-tools-are-adapters), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__records_are_markdown_in_git {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify recordsAreMarkdownInGit; }
    }
}
