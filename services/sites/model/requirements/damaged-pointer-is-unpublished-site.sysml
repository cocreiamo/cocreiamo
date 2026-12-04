package DamagedPointerIsUnpublishedSite {
    private import Sites::*;
    private import Traceability::*;

    requirement damagedPointerIsUnpublishedSite {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A pointer to the live version that cannot be read, or that
             * names anything other than a version, shall be treated as a
             * site with no version live, never as a path to other files. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy damagedPointerIsUnpublishedSite by sites.server;

    verification def test_damaged_pointer_is_unpublished_site {
        subject server : Server;
        objective { verify damagedPointerIsUnpublishedSite; }
    }

    verification def test_damaged_pointer_is_unpublished_site_for_any_text {
        subject server : Server;
        objective { verify damagedPointerIsUnpublishedSite; }
    }

    verification def test_damaged_pointer_is_unpublished_site_for_any_text_detects_violation {
        subject server : Server;
        objective { verify damagedPointerIsUnpublishedSite; }
    }
}
