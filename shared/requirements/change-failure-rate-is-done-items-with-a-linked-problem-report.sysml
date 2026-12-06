package ChangeFailureRateIsDoneItemsWithALinkedProblemReport {
    private import Shared::*;
    private import Traceability::*;

    requirement changeFailureRateIsDoneItemsWithALinkedProblemReport {
        doc /* The change failure rate (the DORA measure of that name) shall be the share of the
             * done work items that a problem report names in its links, the escaped defects of
             * a work item being the number of such reports, counted only when the work item is
             * done.
             * Information need: how often does a delivered change need a correction.
             * Indicator: the change failure rate of the period; decision criterion: a rise over
             * two consecutive periods opens a work item to find its cause.
             * Derived measure: change failure rate; function: done work items with at least one
             * escaped defect divided by done work items.
             * Base measures: done work item and escaped defect; method: read the state and the
             * links of the records; scale: ratio, counts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "How often a delivered change needs a correction shows its quality."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy changeFailureRateIsDoneItemsWithALinkedProblemReport by toolchain;

    verification def test_change_failure_rate_is_done_items_with_a_linked_problem_report {
        subject tools : Toolchain;
        objective { verify changeFailureRateIsDoneItemsWithALinkedProblemReport; }
    }
}
