package TheStateOfAPullRequestIsReadAfterEachCommandThatChangesIt {
    private import Shared::*;
    private import Traceability::*;

    requirement theStateOfAPullRequestIsReadAfterEachCommandThatChangesIt {
        doc /* An agent that changes the state of a pull request shall read the state back after the command and never assume it. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "A toggle that failed on a gateway error cancelled a heavy run without being noticed."; status = RequirementStatus::proposed; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy theStateOfAPullRequestIsReadAfterEachCommandThatChangesIt by toolchain;

    verification def test_the_state_of_a_pull_request_is_read_after_each_command_that_changes_it {
        subject tools : Toolchain;
        objective { verify theStateOfAPullRequestIsReadAfterEachCommandThatChangesIt; }
    }
}
