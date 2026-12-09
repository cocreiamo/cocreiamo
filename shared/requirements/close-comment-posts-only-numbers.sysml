package CloseCommentPostsOnlyNumbers {
    private import Shared::*;
    private import Traceability::*;

    requirement closeCommentPostsOnlyNumbers {
        doc /* The command that posts the close comment shall refuse
             * any line that is not a known key with a whole number,
             * and build the comment from the keys, never from the
             * text it was given. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-the-flow-of-a-lot-is-written-once"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The close comment is built from keys and counts, so text cannot be injected."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy closeCommentPostsOnlyNumbers by toolchain;

    verification def test_close_comment_posts_only_numbers {
        subject tools : Toolchain;
        objective { verify closeCommentPostsOnlyNumbers; }
    }
}
