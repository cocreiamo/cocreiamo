package ThePlatformContractMatchesThePlatform {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement thePlatformContractMatchesThePlatform {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* Each value of the platform contract shall be read from the
             * platform in the plan of the platform unit that creates it,
             * and a difference shall fail that plan. */
        subject sys : System;
    }

    satisfy thePlatformContractMatchesThePlatform by infrastructure;

    verification def test_the_platform_contract_matches_the_platform {
        subject sys : System;
        objective { verify thePlatformContractMatchesThePlatform; }
    }
}
