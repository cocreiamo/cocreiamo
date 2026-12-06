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
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::functional; rationale = "Partial work of a killed run holds an unknown state, and a fresh run is the only one that can be judged."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aFailedRunRestartsFreshFromTheRecord by toolchain;

    verification def test_a_failed_run_restarts_fresh_from_the_record {
        subject tools : Toolchain;
        objective { verify aFailedRunRestartsFreshFromTheRecord; }
    }
}
