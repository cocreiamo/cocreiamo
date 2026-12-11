package APlanRunsOnlyForAChangeAPlanReads {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aPlanRunsOnlyForAChangeAPlanReads {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        doc /* The plan of a change shall run for a change a plan reads and when
             * it cannot be told what changed, and shall succeed saying why it
             * did not run for a pull request from a fork, a push or a change no
             * plan reads, so that a required plan blocks only when it is red. */
        subject repo : Repository;
    }

    satisfy aPlanRunsOnlyForAChangeAPlanReads by infrastructure.repository;

    verification def test_a_plan_runs_only_for_a_change_a_plan_reads {
        subject repo : Repository;
        objective { verify aPlanRunsOnlyForAChangeAPlanReads; }
    }

    verification def test_a_plan_runs_only_for_a_change_a_plan_reads_the_command {
        subject repo : Repository;
        objective { verify aPlanRunsOnlyForAChangeAPlanReads; }
    }
}
