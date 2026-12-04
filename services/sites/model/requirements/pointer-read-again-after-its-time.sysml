package PointerReadAgainAfterItsTime {
    private import Sites::*;
    private import Traceability::*;

    requirement pointerReadAgainAfterItsTime {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall read the pointer to the live version again once the time it trusts a pointer has passed, and at every request when that time is zero, so that a rollback is seen. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::quality; rationale = "A rollback must reach the visitors within a time that is known."; }
        subject server : Server;
    }

    satisfy pointerReadAgainAfterItsTime by sites.server;

    verification def test_a_rollback_is_seen_once_the_pointer_has_expired_and_not_before {
        subject server : Server;
        objective { verify pointerReadAgainAfterItsTime; }
    }

    verification def test_a_rollback_is_seen_at_once_when_the_time_is_zero {
        subject server : Server;
        objective { verify pointerReadAgainAfterItsTime; }
    }
}
