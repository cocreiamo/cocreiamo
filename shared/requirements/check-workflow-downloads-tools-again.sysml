package CheckWorkflowDownloadsToolsAgain {
    private import Shared::*;
    private import Traceability::*;

    requirement checkWorkflowDownloadsToolsAgain {
        doc /* The reusable workflow that installs the tools of its caller
             * shall install them from the lock file with three attempts,
             * each after the first only when the one before failed and
             * after a pause, the first two allowed to fail and the last
             * not, keeping the downloaded archives, and only them, in a
             * cache restored before the install under a key of the system,
             * the task runner and the lock file and saved once after it, by
             * a push to the default branch or a start by hand from it,
             * under the key restored; the setup action stays outside those
             * attempts with its own tool cache off. A download that arrives
             * wrong then does not fail a job that the lock file shows to be
             * right. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "A bad download must not fail a job whose lock file is right."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy checkWorkflowDownloadsToolsAgain by toolchain;

    verification def test_check_workflow_downloads_tools_again {
        subject tools : Toolchain;
        objective { verify checkWorkflowDownloadsToolsAgain; }
    }
}
