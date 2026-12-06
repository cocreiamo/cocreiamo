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
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "Partial work of a killed run holds an unknown state, and a fresh run is the only one that can be judged."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aFailedRunRestartsFreshFromTheRecord by toolchain;

    verification def test_a_failed_run_restarts_fresh_from_the_record {
        subject tools : Toolchain;
        objective { verify aFailedRunRestartsFreshFromTheRecord; }
    }
}
