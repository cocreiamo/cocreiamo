package TheBaselineChangesOnlyWithADecisionOfTheFounder {
    private import Shared::*;
    private import Traceability::*;

    requirement theBaselineChangesOnlyWithADecisionOfTheFounder {
        doc /* The set check shall fault a change to the baseline that carries no decision record of the founder for the entry it changes. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.6.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder's yes is what fixes a baseline, so no change may move it without that yes on record."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        assume constraint baseRevisionIsReachable { doc /* The base revision of the change is reachable from the checkout; without one the comparison is skipped and reported. */ }
    }

    satisfy theBaselineChangesOnlyWithADecisionOfTheFounder by toolchain;

    verification def test_the_baseline_changes_only_with_a_decision_of_the_founder {
        subject tools : Toolchain;
        objective { verify theBaselineChangesOnlyWithADecisionOfTheFounder; }
    }
}
