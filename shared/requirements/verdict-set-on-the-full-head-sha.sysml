package VerdictSetOnTheFullHeadSha {
    private import Shared::*;
    private import Traceability::*;

    requirement verdictSetOnTheFullHeadSha {
        doc /* The command that sets the verdict shall take the pull request
             * and the full commit the judge read, and set only the declared
             * context with a state of the declared three on the judged
             * commit; it refuses anything but a full commit hash, a commit
             * that is not one of that pull request or is the head of
             * another open one, and a list of commits cut short that does
             * not hold it (saying so), posting nothing. Its proof mode
             * writes a different declared context and never the real one.
             * It reads the head last, and when the head is no longer the
             * judged commit it still records the verdict on the judged
             * commit, says that the lot must be judged again, and exits
             * non-zero. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A verdict must be bound to the exact commit that was judged."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame WhoeverJudgesAChangeIsIndependentOfWhoeverWroteIt::whoeverJudgesAChangeIsIndependentOfWhoeverWroteIt;
        subject tools : Toolchain;
    }

    satisfy verdictSetOnTheFullHeadSha by toolchain;

    verification def test_verdict_set_on_the_full_head_sha {
        subject tools : Toolchain;
        objective { verify verdictSetOnTheFullHeadSha; }
    }
}
