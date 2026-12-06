package APreviewAnswersOnlyAtAPreviewName {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewAnswersOnlyAtAPreviewName {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall serve the preview of a pull request only at a name made of pr-, the number of the pull request and the name of a preview host of the list of sites, and shall answer every other name as it did before previews exist. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::functional; rationale = "A pull request must never be able to reach, or be taken for, the live version of a site."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject server : Server;
    }

    satisfy aPreviewAnswersOnlyAtAPreviewName by sites.server;

    verification def test_a_preview_is_served_at_the_name_of_its_pull_request {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_pull_request_without_a_preview_answers_not_found {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_preview_is_reachable_only_at_a_preview_name {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_preview_entry_never_serves_as_a_live_name {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_publication_under_a_prefix_touches_nothing_else {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_old_versions_of_a_preview_are_removed_under_its_prefix_alone {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_preview_name_is_a_pull_request_number_and_a_host {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }
}
