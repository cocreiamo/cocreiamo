package CredentialsNeverListOrDelete {
    private import BuildCache::*;
    private import Traceability::*;

    requirement credentialsNeverListOrDelete {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The credentials shall allow reading and writing an object and
             * nothing else: never listing, deleting or copying objects,
             * nor reading or changing the bucket. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy credentialsNeverListOrDelete by buildCache.issuer;

    verification def test_credentials_never_list_or_delete {
        subject issuer : Issuer;
        objective { verify credentialsNeverListOrDelete; }
    }
}
