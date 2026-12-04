package RotatedKeyAcceptedOnceItsSetIsRead {
    private import BuildCache::*;
    private import Traceability::*;

    requirement rotatedKeyAcceptedOnceItsSetIsRead {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The service shall accept a token signed by a key that the hosting platform added to its set once the service reads the new set, and refuse it before. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::functional; rationale = "The hosting platform rotates its keys, and writers must be accepted again without a deploy."; }
        subject issuer : Issuer;
    }

    satisfy rotatedKeyAcceptedOnceItsSetIsRead by buildCache.issuer;

    verification def test_a_rotated_key_is_accepted_once_the_new_set_is_read {
        subject issuer : Issuer;
        objective { verify rotatedKeyAcceptedOnceItsSetIsRead; }
    }
}
