package RejectedVerdictsAreCountedFromTheLog {
    private import Shared::*;
    private import Traceability::*;

    requirement rejectedVerdictsAreCountedFromTheLog {
        doc /* The rejected verdicts of a work item shall be the number of entries of the Log of its
             * record that state a verdict rejected by a named agent, and their share of all its
             * verdicts; an entry that is not of that form is not counted. This measure
             * belongs to the work of agents and has no DORA name.
             * Information need: how often does a judge refuse what an author delivers.
             * Indicator: the rejected verdict rate of the period; decision criterion: a rise over
             * two consecutive periods opens a work item to find its cause, and the autonomy
             * level of a class moves up only while the rate does not rise.
             * Derived measure: rejected verdict rate; function: rejected verdicts divided by
             * verdicts.
             * Base measures: verdict and rejected verdict; method: read the entries of the Log
             * of the form `verdict <accepted|rejected> by <agent> / <instance> (<model>)`; scale:
             * ratio, counts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "The rate of refused work sets how much autonomy a class of work has."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy rejectedVerdictsAreCountedFromTheLog by toolchain;

    verification def test_rejected_verdicts_are_counted_from_the_log {
        subject tools : Toolchain;
        objective { verify rejectedVerdictsAreCountedFromTheLog; }
    }
}
