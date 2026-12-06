package TheAddressesOfPeopleAndChannelsAreHeldOutsideEveryPublicRecord {
    private import Shared::*;
    private import Traceability::*;

    requirement theAddressesOfPeopleAndChannelsAreHeldOutsideEveryPublicRecord {
        doc /* The router shall hold the addresses of the people and the channels that it uses outside every public record. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An address in a public record exposes the person and the channel to unsolicited contact."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Router;
    }

    satisfy theAddressesOfPeopleAndChannelsAreHeldOutsideEveryPublicRecord by router;

    verification def test_the_addresses_of_people_and_channels_are_held_outside_every_public_record {
        subject tools : Router;
        objective { verify theAddressesOfPeopleAndChannelsAreHeldOutsideEveryPublicRecord; }
    }
}
