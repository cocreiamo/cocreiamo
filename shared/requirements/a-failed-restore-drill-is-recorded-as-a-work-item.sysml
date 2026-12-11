package AFailedRestoreDrillIsRecordedAsAWorkItem {
    private import Shared::*;
    private import Traceability::*;

    requirement aFailedRestoreDrillIsRecordedAsAWorkItem {
        doc /* A restore drill that fails shall write an open work item that names the run, through the one
             * pull request of the drill, which a later failure updates instead of opening another. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-backup-recovery-point-and-time-are-24-hours"; }
        @Characteristics { type = RequirementType::quality; rationale = "A scheduled check that fails in silence is a check nobody runs."; }
        frame BackupsAreProven::backupsAreProven;
        subject tools : BackupService;
    }

    satisfy aFailedRestoreDrillIsRecordedAsAWorkItem by backups;

    verification def test_a_failed_restore_drill_is_recorded_as_a_work_item {
        subject tools : BackupService;
        objective { verify aFailedRestoreDrillIsRecordedAsAWorkItem; }
    }

    verification def test_a_failed_restore_drill_is_recorded_as_a_work_item_detects_violation {
        subject tools : BackupService;
        objective { verify aFailedRestoreDrillIsRecordedAsAWorkItem; }
    }
}
