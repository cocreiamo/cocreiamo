package EveryFileHasTypeAndCacheRule {
    private import Sites::*;
    private import Traceability::*;

    requirement everyFileHasTypeAndCacheRule {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Every file shall be served with the content type of its
             * extension and with a cache rule of its kind: pages are
             * checked again at every visit, files named by a hash of
             * their content are kept, the rest is kept briefly. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy everyFileHasTypeAndCacheRule by sites.server;

    verification def test_every_file_has_type_and_cache_rule {
        subject server : Server;
        objective { verify everyFileHasTypeAndCacheRule; }
    }

    verification def test_an_svg_is_not_given_a_charset {
        subject server : Server;
        objective { verify everyFileHasTypeAndCacheRule; }
    }
}
