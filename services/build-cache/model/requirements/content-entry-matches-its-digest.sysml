package ContentEntryMatchesItsDigest {
    private import BuildCache::*;
    private import Traceability::*;

    requirement contentEntryMatchesItsDigest {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* An entry of the content-addressed store whose content does not
             * have the digest its key names shall never be stored. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        subject issuer : Issuer;
    }

    satisfy contentEntryMatchesItsDigest by buildCache.issuer;

    verification def test_content_entry_matches_its_digest {
        subject issuer : Issuer;
        objective { verify contentEntryMatchesItsDigest; }
    }
}
