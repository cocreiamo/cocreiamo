package UnpublishedSiteSaysSo {
    private import Sites::*;
    private import Traceability::*;

    requirement unpublishedSiteSaysSo {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A site with no version live shall answer that it is not
             * available yet, never with an empty or partial site. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy unpublishedSiteSaysSo by sites.server;

    verification def test_unpublished_site_says_so {
        subject server : Server;
        objective { verify unpublishedSiteSaysSo; }
    }

    verification def test_a_site_that_was_never_published_answers_unavailable {
        subject server : Server;
        objective { verify unpublishedSiteSaysSo; }
    }
}
