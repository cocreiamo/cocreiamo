package ReworkRateIsDoneItemsReopenedOrRejudged {
    private import Shared::*;
    private import Traceability::*;

    requirement reworkRateIsDoneItemsReopenedOrRejudged {
        doc /* The rework rate (the DORA measure of that name, taken here as the share of the done
             * work items that had to be done again, where DORA counts the unplanned deployments
             * that repair a defect, which the change failure rate already holds) shall be the
             * share of the done work items whose record left the state done in the history or
             * whose Log holds a verdict after the first.
             * Information need: how often is the work of a work item redone after it was judged
             * done.
             * Indicator: the rework rate of the period; decision criterion: a rise over two
             * consecutive periods opens a work item to find its cause.
             * Derived measure: rework rate; function: done work items with a reopening or a
             * re-judgement divided by done work items.
             * Base measures: reopening (a version of the record in done followed by one that is
             * not) and re-judgement (a verdict after the first); method: read the history of the
             * file and the Log; scale: ratio, counts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "Work redone after it was judged done is a cost the founder must see."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy reworkRateIsDoneItemsReopenedOrRejudged by toolchain;

    verification def test_rework_rate_is_done_items_reopened_or_rejudged {
        subject tools : Toolchain;
        objective { verify reworkRateIsDoneItemsReopenedOrRejudged; }
    }
}
