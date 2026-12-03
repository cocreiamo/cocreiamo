package NewestVersionsKept {
    private import Sites::*;
    private import Traceability::*;

    requirement newestVersionsKept {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* After a publication only the newest versions, up to a
             * fixed count, shall remain in the store of the site; the
             * older ones shall be removed. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy newestVersionsKept by sites.publisher;

    verification def test_newest_versions_kept {
        subject publisher : Publisher;
        objective { verify newestVersionsKept; }
    }
}
