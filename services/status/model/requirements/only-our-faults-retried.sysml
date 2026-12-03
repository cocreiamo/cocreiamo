package OnlyOurFaultsRetried {
    private import Status::*;
    private import Traceability::*;

    requirement onlyOurFaultsRetried {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A site that does not answer shall be a result and never a fault:
             * only a fault of the service itself shall send the checks back to
             * be made again. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy onlyOurFaultsRetried by status.monitor;

    verification def test_only_our_faults_retried {
        subject monitor : Monitor;
        objective { verify onlyOurFaultsRetried; }
    }
}
