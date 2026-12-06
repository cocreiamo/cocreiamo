package TheCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch {
    private import Shared::*;
    private import Traceability::*;

    requirement theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch {
        doc /* A workflow shall save the cache of downloaded tools only on a
             * run of the default branch. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A cache written from a branch can carry a tampered tool into every later run."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch by toolchain;

    verification def test_the_cache_of_downloaded_tools_is_saved_only_from_the_default_branch {
        subject tools : Toolchain;
        objective { verify theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch; }
    }
}
