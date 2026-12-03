package ParentSecretNeverLeaves {
    private import BuildCache::*;
    private import Traceability::*;

    requirement parentSecretNeverLeaves {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The secret the credentials are derived from shall never be in
             * a response. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy parentSecretNeverLeaves by buildCache.issuer;

    verification def test_parent_secret_never_leaves {
        subject issuer : Issuer;
        objective { verify parentSecretNeverLeaves; }
    }
}
