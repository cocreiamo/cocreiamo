package LotCloseCommentWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement lotCloseCommentWellFormed {
        doc /* The close comment of a lot shall be one fenced block of
             * the keys of its form, each a count, and nothing else. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-the-flow-of-a-lot-is-written-once"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Status tools read the close comment, so its form must be fixed."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy lotCloseCommentWellFormed by toolchain;

    verification def test_lot_close_comment_well_formed {
        subject tools : Toolchain;
        objective { verify lotCloseCommentWellFormed; }
    }
}
