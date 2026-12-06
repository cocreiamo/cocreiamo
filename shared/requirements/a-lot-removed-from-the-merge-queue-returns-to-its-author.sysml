package ALotRemovedFromTheMergeQueueReturnsToItsAuthor {
    private import Shared::*;
    private import Traceability::*;

    requirement aLotRemovedFromTheMergeQueueReturnsToItsAuthor {
        doc /* The dispatcher shall treat the removal of a lot from the merge
             * queue as an event that starts one fix run of its author, naming
             * the check that failed and starting from the current default
             * branch. */
        frame UnjudgedChange::unjudgedChange;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::functional; rationale = "A green verdict is not a merge, and a lot that the queue rejects must not be left standing."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aLotRemovedFromTheMergeQueueReturnsToItsAuthor by toolchain;

    verification def test_a_lot_removed_from_the_merge_queue_returns_to_its_author {
        subject tools : Toolchain;
        objective { verify aLotRemovedFromTheMergeQueueReturnsToItsAuthor; }
    }
}
