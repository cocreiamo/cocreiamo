package CommitMomentWithinBudget {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R23'> commitMomentWithinBudget {
        doc /* The checks of the commit moment of this repository shall
             * be run by a job that cannot exceed the budget of the
             * moment on the hosted runner class held by this
             * requirement. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "The commit moment must stay fast enough to run on every commit."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
        // Includes the installation of the tools from a cold cache and
        // the export of the model; holds on a hosted runner of a public
        // repository (4 vCPU, 16 GB). Evidence: the jobs of the check
        // workflow of 2026-11-28 took 48 s to 71 s as GitHub reports.
        attribute maxCommitMomentSeconds : ISQ::DurationValue = 300 [SI::s];
    }

    satisfy commitMomentWithinBudget by toolchain;

    verification def test_R23_commit_moment_within_budget {
        subject tools : Toolchain;
        objective { verify commitMomentWithinBudget; }
    }
}
