package OnlyDefaultBranchConfigures {
    private import Status::*;
    private import Traceability::*;

    requirement onlyDefaultBranchConfigures {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The configuration shall be accepted only from a job run for the
             * default branch, started by a change of it or by hand on it. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy onlyDefaultBranchConfigures by status.monitor;

    verification def test_only_default_branch_configures {
        subject monitor : Monitor;
        objective { verify onlyDefaultBranchConfigures; }
    }
}
