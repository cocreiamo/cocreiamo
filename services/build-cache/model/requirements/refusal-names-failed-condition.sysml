package RefusalNamesFailedCondition {
    private import BuildCache::*;
    private import Traceability::*;

    requirement refusalNamesFailedCondition {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A refusal of a verified token shall name the condition that
             * failed, by the name of its claim, and shall not repeat the
             * value the token gave. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy refusalNamesFailedCondition by buildCache.issuer;

    verification def test_refusal_names_failed_condition {
        subject issuer : Issuer;
        objective { verify refusalNamesFailedCondition; }
    }

    verification def test_refusal_names_failed_condition_for_any_claim {
        subject issuer : Issuer;
        objective { verify refusalNamesFailedCondition; }
    }

    verification def test_refusal_names_failed_condition_for_any_claim_detects_violation {
        subject issuer : Issuer;
        objective { verify refusalNamesFailedCondition; }
    }
}
