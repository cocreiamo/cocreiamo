package ARegisterEveryLaneAddsToHoldsOneEntryPerFile {
    private import Shared::*;
    private import Traceability::*;

    requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile {
        doc /* The toolchain shall keep each entry of a register that
             * every lane adds to (the in-house components, the files
             * written from CUE, the generated workflows, and the tasks
             * of a folder whose configuration of the task runner includes
             * task files, but for a task that pins tools of its own,
             * which the updater of versions reads only from that
             * configuration) in a file of its own, named from the key of the
             * entry, so that two changes that add or judge different
             * entries never edit the same file. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-flow-without-hotspots"; }
        @Characteristics { type = RequirementType::quality; rationale = "The merge queue of GitHub runs no local merge driver, so every merge left the other open pull requests conflicting on the one list of in-house components, then on the lists of the files written from CUE and of the workflows, and five to eight open pull requests at a time edited each of the four task lists of the task runner."; }
        subject tools : Toolchain;
    }

    satisfy aRegisterEveryLaneAddsToHoldsOneEntryPerFile by toolchain;

    verification def test_a_register_every_lane_adds_to_holds_one_entry_per_file {
        subject tools : Toolchain;
        objective { verify aRegisterEveryLaneAddsToHoldsOneEntryPerFile; }
    }
}
