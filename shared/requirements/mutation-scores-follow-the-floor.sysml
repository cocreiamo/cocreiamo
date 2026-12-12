package MutationScoresFollowTheFloor {
    private import Shared::*;
    private import Traceability::*;

    requirement mutationScoresFollowTheFloor {
        doc /* The mutation task of every package that has a mutation floor shall fail when the
             * mutation score is below that floor, and when it is more than one point above it, so
             * that the floor is raised in the same change that raised the score and never lowered.
             * The score is the evidence that the tests of a check have been seen failing: a check
             * needs a hand-written companion only where mutation does not reach its code, and the
             * list of those companions, each with its reason, is kept in one place. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-mutation-testing-renovate-and-the-agent-port"; }
        @Characteristics { type = RequirementType::quality; rationale = "A test that passes on a mutant does not see its code fail; a floor below the score lets the score fall back unseen."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
        attribute maxPointsAboveFloor : ScalarValues::Integer = 1;
    }

    satisfy mutationScoresFollowTheFloor by toolchain;

    verification def test_mutation_scores_follow_the_floor {
        subject tools : Toolchain;
        objective { verify mutationScoresFollowTheFloor; }
    }

}
