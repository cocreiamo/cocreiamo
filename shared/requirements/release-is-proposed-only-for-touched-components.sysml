package ReleaseIsProposedOnlyForTouchedComponents {
    private import Shared::*;
    private import Traceability::*;

    requirement releaseIsProposedOnlyForTouchedComponents {
        doc /* A release pull request shall propose a new version only for the components
             * touched since their last tag, as the commit scopes and the build graph say. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::quality; rationale = "An untouched component is never released again for nothing."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy releaseIsProposedOnlyForTouchedComponents by toolchain;

    verification def test_release_is_proposed_only_for_touched_components {
        subject tools : Toolchain;
        objective { verify releaseIsProposedOnlyForTouchedComponents; }
    }
}
