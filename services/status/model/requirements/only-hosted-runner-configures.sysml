package OnlyHostedRunnerConfigures {
    private import Status::*;
    private import Traceability::*;

    requirement onlyHostedRunnerConfigures {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The configuration shall be accepted only from a job that runs on a
             * machine of the hosting platform. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy onlyHostedRunnerConfigures by status.monitor;

    verification def test_only_hosted_runner_configures {
        subject monitor : Monitor;
        objective { verify onlyHostedRunnerConfigures; }
    }
}
