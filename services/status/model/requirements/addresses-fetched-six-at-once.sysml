package AddressesFetchedSixAtOnce {
    private import Status::*;
    private import Traceability::*;

    requirement addressesFetchedSixAtOnce {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The service shall fetch at most six addresses at the same time while it consumes a message of checks. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A limit on parallel fetches keeps the Worker within the connections the platform allows."; }
        subject monitor : Monitor;
    }

    satisfy addressesFetchedSixAtOnce by status.monitor;

    verification def test_at_most_six_addresses_are_fetched_at_once {
        subject monitor : Monitor;
        objective { verify addressesFetchedSixAtOnce; }
    }
}
