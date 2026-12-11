package APreviewIsNeverIndexed {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewIsNeverIndexed {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall mark every response at the name of a preview, its pages, redirects, errors and refusals included, as not to be indexed nor followed, and shall not so mark the live sites. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::functional; rationale = "A page that is not yet the site must not be found by a search engine."; }
        subject server : Server;
    }

    satisfy aPreviewIsNeverIndexed by sites.server;

    verification def test_a_preview_is_never_indexed {
        subject server : Server;
        objective { verify aPreviewIsNeverIndexed; }
    }

    verification def test_a_preview_is_never_indexed_detects_violation {
        subject server : Server;
        objective { verify aPreviewIsNeverIndexed; }
    }
}
