package WritersListWellFormed {
    private import BuildCache::*;
    private import Traceability::*;

    requirement writersListWellFormed {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Every entry of the list of writers shall name one repository
             * of the organization by its identifiers and its name, and
             * only workflow files of that repository as they are in its
             * default branch. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy writersListWellFormed by buildCache.issuer;

    verification def test_writers_list_well_formed {
        subject issuer : Issuer;
        objective { verify writersListWellFormed; }
    }
}
