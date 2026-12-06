package EveryPathThatGovernsThePlatformHasAFounderOwner {
    private import Shared::*;
    private import Traceability::*;

    requirement everyPathThatGovernsThePlatformHasAFounderOwner {
        doc /* Every path that governs the platform, a decision, the strategy,
             * the portfolio, a release route or the list of writers shall have
             * the founder team as code owner. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A change to what governs the platform must reach the founder team for review."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy everyPathThatGovernsThePlatformHasAFounderOwner by toolchain;

    verification def test_every_path_that_governs_the_platform_has_a_founder_owner {
        subject tools : Toolchain;
        objective { verify everyPathThatGovernsThePlatformHasAFounderOwner; }
    }
}
