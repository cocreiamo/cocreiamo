package RollbackPointsAtEarlierVersion {
    private import Sites::*;
    private import Traceability::*;

    requirement rollbackPointsAtEarlierVersion {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A rollback shall move the pointer to the version published
             * before the live one, or to the version named, uploading
             * nothing, and shall be refused when that version is not in
             * the store. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy rollbackPointsAtEarlierVersion by sites.publisher;

    verification def test_rollback_points_at_earlier_version {
        subject publisher : Publisher;
        objective { verify rollbackPointsAtEarlierVersion; }
    }
}
