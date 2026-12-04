package NetworkFaultNotAnsweredAsBadToken {
    private import BuildCache::*;
    private import Traceability::*;

    requirement networkFaultNotAnsweredAsBadToken {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The service shall fail with the fault of the network, never with the refusal of an unauthenticated token, when the keys of the hosting platform cannot be fetched. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::quality; rationale = "A fault of the network must not tell a writer that its token is bad."; }
        subject issuer : Issuer;
    }

    satisfy networkFaultNotAnsweredAsBadToken by buildCache.issuer;

    verification def test_a_fault_of_the_network_is_not_answered_as_a_bad_token {
        subject issuer : Issuer;
        objective { verify networkFaultNotAnsweredAsBadToken; }
    }

    verification def test_a_fault_of_the_network_is_not_answered_as_a_bad_token_detects_violation {
        subject issuer : Issuer;
        objective { verify networkFaultNotAnsweredAsBadToken; }
    }
}
