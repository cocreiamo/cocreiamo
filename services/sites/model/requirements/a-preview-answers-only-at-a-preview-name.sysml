package APreviewAnswersOnlyAtAPreviewName {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewAnswersOnlyAtAPreviewName {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall serve the preview of a pull request only at a name made of pr-, the number of the pull request and a preview host of the list of sites, from the store that entry names; it shall answer a name the list holds as it did before previews existed, and shall never serve a preview host, or a pull request in front of a live name, as a site. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::functional; rationale = "A pull request must never be able to reach, or be taken for, the live version of a site."; }
        subject server : Server;
    }

    satisfy aPreviewAnswersOnlyAtAPreviewName by sites.server;

    verification def test_a_preview_answers_only_at_a_preview_name {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_preview_answers_only_at_a_preview_name_detects_violation {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_preview_answers_only_at_a_preview_name_from_its_own_prefix {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }

    verification def test_a_preview_answers_only_at_a_preview_name_read_strictly {
        subject server : Server;
        objective { verify aPreviewAnswersOnlyAtAPreviewName; }
    }
}
