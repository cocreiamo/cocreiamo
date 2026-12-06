package APreviewIsPublishedByTheDefaultBranch {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewIsPublishedByTheDefaultBranch {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The workflow that holds the credential of a preview bucket shall be reusable, shall be called only by a workflow started by workflow_run alone, shall take the number of the pull request from the event and refuse anything but an integer, and shall not check out the repository of the pull request. The check reads the text of the workflows; a workflow that builds its own path to the credential is for the reviewer. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::functional; rationale = "No job started by a pull request may hold a secret, and the file that does hold it must be the default branch's."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject publisher : Publisher;
    }

    satisfy aPreviewIsPublishedByTheDefaultBranch by sites.publisher;

    verification def test_a_preview_is_published_by_the_default_branch {
        subject publisher : Publisher;
        objective { verify aPreviewIsPublishedByTheDefaultBranch; }
    }

    verification def test_a_preview_is_published_by_the_default_branch_detects_violation {
        subject publisher : Publisher;
        objective { verify aPreviewIsPublishedByTheDefaultBranch; }
    }
}
