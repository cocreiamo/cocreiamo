package EveryWorkerDeclaresItsLogsAndRecordsNoInvocation {
    private import Shared::*;
    private import Traceability::*;

    requirement everyWorkerDeclaresItsLogsAndRecordsNoInvocation {
        doc /* The configuration of every Worker shall declare its head sampling rate of logs and turn off the invocation logs, which record the URL with its query and the request headers. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-content-ledger-and-logs-are-three-flows-apart"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The invocation log copies what a visitor put in the address and the headers into the logs; the logs keep only errors, exceptions and latencies."; status = RequirementStatus::proposed; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy everyWorkerDeclaresItsLogsAndRecordsNoInvocation by toolchain;

    verification def test_every_worker_declares_its_logs_and_records_no_invocation {
        subject tools : Toolchain;
        objective { verify everyWorkerDeclaresItsLogsAndRecordsNoInvocation; }
    }

    verification def test_every_worker_declares_its_logs_and_records_no_invocation_detects_violation {
        subject tools : Toolchain;
        objective { verify everyWorkerDeclaresItsLogsAndRecordsNoInvocation; }
    }
}
