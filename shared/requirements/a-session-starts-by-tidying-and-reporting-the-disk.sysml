package ASessionStartsByTidyingAndReportingTheDisk {
    private import Shared::*;
    private import Traceability::*;

    requirement aSessionStartsByTidyingAndReportingTheDisk {
        doc /* The settings of the agent tool shall hold an entry that runs the
             * tidy and the disk tasks at the start of a session, written and
             * checked by the installation. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'functional'; rationale = "A lifecycle that no one runs does not happen."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aSessionStartsByTidyingAndReportingTheDisk by toolchain;

    verification def test_a_session_starts_by_tidying_and_reporting_the_disk {
        subject tools : Toolchain;
        objective { verify aSessionStartsByTidyingAndReportingTheDisk; }
    }
}
