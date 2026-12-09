package DeadlinesAreWatchedEveryDay {
    private import Shared::*;
    private import Traceability::*;

    requirement deadlinesAreWatchedEveryDay {
        doc /* The register of deadlines shall be scanned every day by a scheduled workflow that
             * files one work item 30 days before each date and another at 7 days while the first is
             * open, files a date that has passed as a problem report, and fails, writing nothing,
             * when the register is empty or an entry has no valid date. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "A deadline that nothing watches expires unseen, and a register read as empty watches nothing."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy deadlinesAreWatchedEveryDay by toolchain;

    verification def test_due_scan_reminds_again_at_seven_days {
        subject tools : Toolchain;
        objective { verify deadlinesAreWatchedEveryDay; }
    }

    verification def test_due_scan_files_a_past_deadline_as_a_problem_report {
        subject tools : Toolchain;
        objective { verify deadlinesAreWatchedEveryDay; }
    }

    verification def test_due_scan_refuses_a_register_it_cannot_read {
        subject tools : Toolchain;
        objective { verify deadlinesAreWatchedEveryDay; }
    }

    verification def test_due_scan_reads_the_register_of_the_platform_folder {
        subject tools : Toolchain;
        objective { verify deadlinesAreWatchedEveryDay; }
    }

    verification def test_due_scan_workflow_runs_every_day {
        subject tools : Toolchain;
        objective { verify deadlinesAreWatchedEveryDay; }
    }
}
