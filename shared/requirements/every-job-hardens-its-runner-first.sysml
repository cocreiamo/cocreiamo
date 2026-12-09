package EveryJobHardensItsRunnerFirst {
    private import Shared::*;
    private import Traceability::*;

    requirement everyJobHardensItsRunnerFirst {
        doc /* Every job of a workflow that runs steps shall start with the hardening of its runner, with an egress policy of audit or block, so that its network use is seen. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-adopt-the-security-workflows-of-the-gap-report"; }
        @Characteristics { type = RequirementType::quality; rationale = "A compromised step is seen reaching a destination nobody declared, and the audit is what the block list is later written from."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy everyJobHardensItsRunnerFirst by toolchain;

    verification def test_every_job_hardens_its_runner_first {
        subject tools : Toolchain;
        objective { verify everyJobHardensItsRunnerFirst; }
    }
}
