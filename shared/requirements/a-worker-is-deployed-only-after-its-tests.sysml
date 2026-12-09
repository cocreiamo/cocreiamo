package AWorkerIsDeployedOnlyAfterItsTests {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorkerIsDeployedOnlyAfterItsTests {
        doc /* A workflow that deploys a Worker shall run the tests of the
             * Worker before the step that deploys it. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "A deployment that skips its tests puts an untested Worker in front of the platform."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy aWorkerIsDeployedOnlyAfterItsTests by toolchain;

    verification def test_a_worker_is_deployed_only_after_its_tests {
        subject tools : Toolchain;
        objective { verify aWorkerIsDeployedOnlyAfterItsTests; }
    }
}
