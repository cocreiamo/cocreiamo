package CacheEntryReadByAnyone {
    private import BuildCache::*;
    private import Traceability::*;

    requirement cacheEntryReadByAnyone {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* An entry of the action cache or of the content-addressed store
             * shall be read by anyone, with no token, at the path the build
             * tool names it by; any other path shall be answered as not
             * found, and a method other than reading or writing as not
             * allowed, naming those that are. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        subject issuer : Issuer;
    }

    satisfy cacheEntryReadByAnyone by buildCache.issuer;

    verification def test_cache_entry_read_by_anyone {
        subject issuer : Issuer;
        objective { verify cacheEntryReadByAnyone; }
    }
}
