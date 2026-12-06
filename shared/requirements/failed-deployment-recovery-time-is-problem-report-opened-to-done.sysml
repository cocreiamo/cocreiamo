package FailedDeploymentRecoveryTimeIsProblemReportOpenedToDone {
    private import Shared::*;
    private import Traceability::*;

    requirement failedDeploymentRecoveryTimeIsProblemReportOpenedToDone {
        doc /* The failed deployment recovery time (the DORA measure of that name) shall be the
             * time from the first commit of a problem report to the commit at which its state last
             * became done, and be absent for a report that is not done.
             * Information need: how long does a failed change stay unrepaired.
             * Indicator: the median recovery time of the period; decision criterion: a rise over
             * two consecutive periods opens a work item to find its cause.
             * Derived measure: recovery time in minutes; function: the difference of the two
             * base measures.
             * Base measures: first commit of the report and commit of its last entry into done;
             * method: read the history of the file and the state of each version; scale: interval,
             * author time of a commit. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "How long a failure stays unrepaired is a measure of resilience."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy failedDeploymentRecoveryTimeIsProblemReportOpenedToDone by toolchain;

    verification def test_failed_deployment_recovery_time_is_problem_report_opened_to_done {
        subject tools : Toolchain;
        objective { verify failedDeploymentRecoveryTimeIsProblemReportOpenedToDone; }
    }
}
