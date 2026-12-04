package WholeHistoryIsScannedForSecretsOnSchedule {
    private import Shared::*;
    private import Traceability::*;

    requirement wholeHistoryIsScannedForSecretsOnSchedule {
        doc /* The whole history of every branch shall be scanned for committed secrets on a
             * schedule, and a finding shall open a work record. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "A secret that slipped past the commit-moment scan is found and rotated."; }
        subject tools : Toolchain;
    }

    satisfy wholeHistoryIsScannedForSecretsOnSchedule by toolchain;

    verification def test_whole_history_is_scanned_for_secrets_on_schedule {
        subject tools : Toolchain;
        objective { verify wholeHistoryIsScannedForSecretsOnSchedule; }
    }
}
