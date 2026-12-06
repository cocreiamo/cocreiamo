package PlatformThingsAreRequestedFromThePlatform {
    private import Shared::*;
    private import Traceability::*;

    requirement platformThingsAreRequestedFromThePlatform {
        doc /* A product repository shall request from the platform, and
             * never change itself, a platform thing: a ruleset, a
             * repository setting, a secret, an application or its reach, a
             * name in the directory or the mail. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-teams-are-product-platform-founder"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "One owner per platform thing keeps its control out of requesters."; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-security-control-lives-with-the-owner-of-the-resource"; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy platformThingsAreRequestedFromThePlatform by toolchain;

    verification def test_platform_things_are_requested_from_the_platform {
        subject tools : Toolchain;
        objective { verify platformThingsAreRequestedFromThePlatform; }
    }
}
