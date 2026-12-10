package EveryPageAnnouncesItsCriticalAssets {
    private import Sites::*;
    private import Traceability::*;

    requirement everyPageAnnouncesItsCriticalAssets {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        doc /* Every page of a published version shall be served with a Link
             * header that preloads each stylesheet the page links and each
             * woff2 font those stylesheets declare, as the built files name
             * them, so that the edge can send them as Early Hints. Assets on
             * another host, and assets past the length a Link header can
             * carry, are not announced. */
        subject server : Server;
    }

    satisfy everyPageAnnouncesItsCriticalAssets by sites.server;

    verification def test_every_page_announces_its_critical_assets {
        subject server : Server;
        objective { verify everyPageAnnouncesItsCriticalAssets; }
    }

    verification def test_every_page_announces_its_critical_assets_detects_violation {
        subject server : Server;
        objective { verify everyPageAnnouncesItsCriticalAssets; }
    }
}
