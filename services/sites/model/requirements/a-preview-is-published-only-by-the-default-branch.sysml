package APreviewIsPublishedOnlyByTheDefaultBranch {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewIsPublishedOnlyByTheDefaultBranch {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The publisher shall publish a preview only in a run of the default branch started by the end of a build of a pull request, taking the number of the pull request from the event and refusing anything but a plain integer; it shall publish nothing for a build of another repository or one that did not succeed, and shall only upload the built files, never run them. The check reads the context the run is given; that the credential of the preview store is reachable only from the default branch is a property of the infrastructure, and a workflow that hands the credential to another command is for the reviewer. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::functional; rationale = "No job a pull request can change may hold a credential, and the file that holds one must be the default branch's."; }
        subject publisher : Publisher;
    }

    satisfy aPreviewIsPublishedOnlyByTheDefaultBranch by sites.publisher;

    verification def test_a_preview_is_published_only_by_the_default_branch {
        subject publisher : Publisher;
        objective { verify aPreviewIsPublishedOnlyByTheDefaultBranch; }
    }

    verification def test_a_preview_is_published_only_by_the_default_branch_detects_violation {
        subject publisher : Publisher;
        objective { verify aPreviewIsPublishedOnlyByTheDefaultBranch; }
    }

    verification def test_a_preview_is_published_only_by_the_default_branch_for_its_own_builds {
        subject publisher : Publisher;
        objective { verify aPreviewIsPublishedOnlyByTheDefaultBranch; }
    }
}
