package OnlyWriterStoresCacheEntry {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyWriterStoresCacheEntry {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* An entry shall be stored only for a job whose token meets every
             * condition on a writer; a request without a token, with a token
             * that is not valid, or for a proposed change, a queued change or
             * another branch stores nothing. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        subject issuer : Issuer;
    }

    satisfy onlyWriterStoresCacheEntry by buildCache.issuer;

    verification def test_only_writer_stores_cache_entry {
        subject issuer : Issuer;
        objective { verify onlyWriterStoresCacheEntry; }
    }
}
