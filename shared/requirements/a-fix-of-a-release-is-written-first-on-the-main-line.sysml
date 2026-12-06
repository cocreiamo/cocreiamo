package AFixOfAReleaseIsWrittenFirstOnTheMainLine {
    private import Shared::*;
    private import Traceability::*;

    requirement aFixOfAReleaseIsWrittenFirstOnTheMainLine {
        doc /* The author of a fix of a released component shall write it first on the default branch and cherry-pick it, naming the original commit, to the backport branch of each release that needs it, never writing it first on a release branch. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A fix written on a release branch first leaves the main line without it."; status = RequirementStatus::proposed; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy aFixOfAReleaseIsWrittenFirstOnTheMainLine by toolchain;

    verification def test_a_fix_of_a_release_is_written_first_on_the_main_line {
        subject tools : Toolchain;
        objective { verify aFixOfAReleaseIsWrittenFirstOnTheMainLine; }
    }
}
