package GeneratedPathsARecordMayTouchAreListedOnceInTheFactoryPolicy {
    private import Shared::*;
    private import Traceability::*;

    requirement generatedPathsARecordMayTouchAreListedOnceInTheFactoryPolicy {
        doc /* The factory policy shall list once the generated paths that a
             * record may touch. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A generated file changes when its source changes, and the scope of a record must allow it without being widened."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy generatedPathsARecordMayTouchAreListedOnceInTheFactoryPolicy by toolchain;

    verification def test_generated_paths_a_record_may_touch_are_listed_once_in_the_factory_policy {
        subject tools : Toolchain;
        objective { verify generatedPathsARecordMayTouchAreListedOnceInTheFactoryPolicy; }
    }
}
