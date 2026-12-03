package HostedJobsWithinBudget {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R40'> hostedJobsWithinBudget {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        doc /* One push shall start no more hosted jobs than the number
             * held by this requirement, which shall fit several times
             * in the number of hosted jobs the organization may run at
             * once. */
        subject pipe : Pipeline;
        // The jobs one event starts, counted over every workflow.
        attribute maxJobsPerPush : ScalarValues::Integer = 4;
        // The limit the hosting platform publishes for standard runners
        // on the organization's plan, read on 2026-11-29.
        attribute maxConcurrentHostedJobs : ScalarValues::Integer = 20;
    }

    satisfy hostedJobsWithinBudget by infrastructure.pipeline;

    verification def test_hosted_jobs_within_budget {
        subject sys : System;
        objective { verify hostedJobsWithinBudget; }
    }
}
