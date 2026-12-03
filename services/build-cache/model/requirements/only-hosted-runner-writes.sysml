package OnlyHostedRunnerWrites {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyHostedRunnerWrites {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Credentials shall be given only to a job that runs on a
             * machine of the hosting platform. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy onlyHostedRunnerWrites by buildCache.issuer;

    verification def test_only_hosted_runner_writes {
        subject issuer : Issuer;
        objective { verify onlyHostedRunnerWrites; }
    }
}
