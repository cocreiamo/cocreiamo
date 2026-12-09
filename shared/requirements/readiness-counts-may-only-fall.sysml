package ReadinessCountsMayOnlyFall {
    private import Shared::*;
    private import Traceability::*;

    requirement readinessCountsMayOnlyFall {
        doc /* The weekly readiness report shall count, per component, every list
             * that may only shrink, the failed scheduled runs, the work branches
             * over their limit, the dead links, the requirements no statement
             * satisfies, the Scorecard gaps and the unmet items of each framework
             * checklist, compare them with the report committed last and
             * name a blocker for each count that grew, for a scheduled run red for
             * more than the limit of this requirement, for a failed restore drill,
             * for a commit moment over its budget and for a secret finding. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-stabilise-everything-around-the-products-before-new-features"; }
        @Characteristics { type = RequirementType::quality; rationale = "A gap that is not counted every week is found when it hurts; a count that may rise is not a freeze that lifts."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // The most days a scheduled workflow may stay red before it blocks.
        // 2 is the figure the founder's decision gave as an example.
        attribute maxDaysScheduledRunRed : ScalarValues::Integer = 2;
    }

    satisfy readinessCountsMayOnlyFall by toolchain;

    verification def test_readiness_threshold_of_a_red_run_is_the_requirements {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_lists_that_only_shrink_are_counted_per_component {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_unsatisfied_requirements_are_counted {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_failed_scheduled_runs_are_read {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_old_branches_are_counted {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_dead_links_are_read {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_scorecard_gaps_are_counted {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_unanswered_checklist_item_is_a_gap {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_committed_checklists_are_well_formed {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_report_is_counts_only {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_one_work_record_is_updated {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_blocker_for_each_trigger {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_committed_report_is_read_back {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }

    verification def test_readiness_counts_may_only_fall {
        subject tools : Toolchain;
        objective { verify readinessCountsMayOnlyFall; }
    }
}
