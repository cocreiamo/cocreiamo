package APlanRunsOnlyForAChangeAPlanReads {
    private import Shared::*;
    private import Traceability::*;

    requirement aPlanRunsOnlyForAChangeAPlanReads {
        doc /* The plan of a change shall run for a change a plan reads and when
             * it cannot be told what changed, and shall succeed saying why it
             * did not run for a pull request from a fork, a push or a change no
             * plan reads, so that a required plan blocks only when it is red. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::functional; rationale = "A required plan that cannot run on a fork or a text-only change would block merges that no plan can judge, and a skipped one would be read as a pass or a fail by the platform."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aPlanRunsOnlyForAChangeAPlanReads by toolchain;

    verification def test_a_plan_runs_only_for_a_change_a_plan_reads {
        subject tools : Toolchain;
        objective { verify aPlanRunsOnlyForAChangeAPlanReads; }
    }
}
