package OneRecordHasOneActiveRun {
    private import Shared::*;
    private import Traceability::*;

    requirement oneRecordHasOneActiveRun {
        doc /* The dispatcher shall keep at most one run of a record active at
             * a time. */
        frame CollidingWork::collidingWork;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "Two runs of one record spend twice and open two competing pull requests."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy oneRecordHasOneActiveRun by toolchain;

    verification def test_one_record_has_one_active_run {
        subject tools : Toolchain;
        objective { verify oneRecordHasOneActiveRun; }
    }
}
