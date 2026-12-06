package AFailedRunRestartsFreshFromTheRecord {
    private import Shared::*;
    private import Traceability::*;

    requirement aFailedRunRestartsFreshFromTheRecord {
        doc /* A failed or cancelled run of an author shall be followed, while
             * the record is open and the attempts are not used, by a new run
             * that starts from the record and the default branch and never
             * from the partial work of the failed run. */
        frame CollidingWork::collidingWork;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "Partial work of a killed run holds an unknown state, and a fresh run is the only one that can be judged."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute runKilledMidway : ScalarValues::Boolean;
        attribute newRunStartsFresh : ScalarValues::Boolean;
        require constraint edgeRunKilledMidway { runKilledMidway implies newRunStartsFresh }
        attribute partialBranchExists : ScalarValues::Boolean;
        attribute partialBranchIsNotReused : ScalarValues::Boolean;
        require constraint edgePartialBranchExists { partialBranchExists implies partialBranchIsNotReused }
        attribute failureIsTheVendors : ScalarValues::Boolean;
        attribute attemptIsNotCounted : ScalarValues::Boolean;
        require constraint edgeFailureIsTheVendors { failureIsTheVendors implies attemptIsNotCounted }
    }

    satisfy aFailedRunRestartsFreshFromTheRecord by toolchain;

    verification def test_a_failed_run_restarts_fresh_from_the_record {
        subject tools : Toolchain;
        objective { verify aFailedRunRestartsFreshFromTheRecord; }
    }
}
