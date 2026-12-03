package WriterGetsTemporaryCredentials {
    private import BuildCache::*;
    private import Traceability::*;

    requirement writerGetsTemporaryCredentials {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A job that meets every condition shall be answered with
             * credentials of the storage that are valid for one bucket,
             * for the folders of the cache alone and for a fixed time of
             * one hour, with the address of the storage and the time they
             * expire. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy writerGetsTemporaryCredentials by buildCache.issuer;

    verification def test_writer_gets_temporary_credentials {
        subject issuer : Issuer;
        objective { verify writerGetsTemporaryCredentials; }
    }
}
