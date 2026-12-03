package NoResponseStored {
    private import BuildCache::*;
    private import Traceability::*;

    requirement noResponseStored {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Every response shall forbid whoever relays it to store it. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy noResponseStored by buildCache.issuer;

    verification def test_no_response_stored {
        subject issuer : Issuer;
        objective { verify noResponseStored; }
    }
}
