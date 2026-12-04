package TheHeartbeatCallsOnlyTheAddressOfTheService {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theHeartbeatCallsOnlyTheAddressOfTheService {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The heartbeat task shall call once the address that the
             * monitoring unit gives, print it never, and call no other
             * address. */
        subject repo : Repository;
    }

    satisfy theHeartbeatCallsOnlyTheAddressOfTheService by infrastructure.repository;

    verification def test_the_heartbeat_calls_only_the_address_of_the_service {
        subject repo : Repository;
        objective { verify theHeartbeatCallsOnlyTheAddressOfTheService; }
    }

    verification def test_the_heartbeat_calls_only_the_address_of_the_service_other_address {
        subject repo : Repository;
        objective { verify theHeartbeatCallsOnlyTheAddressOfTheService; }
    }
}
