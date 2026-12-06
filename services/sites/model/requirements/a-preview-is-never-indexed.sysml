package APreviewIsNeverIndexed {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewIsNeverIndexed {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall mark every response of a preview, errors and redirects included, with X-Robots-Tag noindex, and shall not mark the live sites. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::functional; rationale = "A page that is not yet the site must not be found by a search engine."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject server : Server;
    }

    satisfy aPreviewIsNeverIndexed by sites.server;

    verification def test_a_preview_is_never_indexed {
        subject server : Server;
        objective { verify aPreviewIsNeverIndexed; }
    }
}
