package ARecordIsADeadEndWhenFinishingWouldTouchFilesOutsideItsTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordIsADeadEndWhenFinishingWouldTouchFilesOutsideItsTouches {
        doc /* The planning step shall stop a record as a dead end and return
             * it to the founder with its signal when finishing it would touch
             * a file outside its touches. */
        frame UnstoppableAgent::unstoppableAgent;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A record that needs a wider scope is not the record the founder wrote."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordIsADeadEndWhenFinishingWouldTouchFilesOutsideItsTouches by toolchain;

    verification def test_a_record_is_a_dead_end_when_finishing_would_touch_files_outside_its_touches {
        subject tools : Toolchain;
        objective { verify aRecordIsADeadEndWhenFinishingWouldTouchFilesOutsideItsTouches; }
    }
}
