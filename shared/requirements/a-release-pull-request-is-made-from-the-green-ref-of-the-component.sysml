package AReleasePullRequestIsMadeFromTheGreenRefOfTheComponent {
    private import Shared::*;
    private import Traceability::*;

    requirement aReleasePullRequestIsMadeFromTheGreenRefOfTheComponent {
        doc /* The release task shall make the release pull request from the
             * green ref of the component. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A release made from another ref could ship a change that never passed."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy aReleasePullRequestIsMadeFromTheGreenRefOfTheComponent by toolchain;

    verification def test_a_release_pull_request_is_made_from_the_green_ref_of_the_component {
        subject tools : Toolchain;
        objective { verify aReleasePullRequestIsMadeFromTheGreenRefOfTheComponent; }
    }
}
