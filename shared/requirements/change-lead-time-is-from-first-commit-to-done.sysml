package ChangeLeadTimeIsFromFirstCommitToDone {
    private import Shared::*;
    private import Traceability::*;

    requirement changeLeadTimeIsFromFirstCommitToDone {
        doc /* The change lead time (the DORA measure of that name) of a work item shall be the
             * time from the first commit of its record to the commit at which its state last
             * became done, and be absent for a record that is not done.
             * Information need: how long does a change take from start to delivery.
             * Indicator: the median change lead time of the period; decision criterion: a rise
             * over two consecutive periods opens a work item to find its cause.
             * Derived measure: change lead time in minutes; function: the difference of the two
             * base measures.
             * Base measures: first commit of the record and commit of its last entry into done;
             * method: read the history of the file and the state of each version; scale: interval,
             * author time of a commit. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "Delivery speed is a measure of the way of working the founder tracks."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy changeLeadTimeIsFromFirstCommitToDone by toolchain;

    verification def test_change_lead_time_is_from_first_commit_to_done {
        subject tools : Toolchain;
        objective { verify changeLeadTimeIsFromFirstCommitToDone; }
    }
}
