package TheLinkCheckFindsADeadRelativeLink {
    private import Shared::*;
    private import Traceability::*;

    requirement theLinkCheckFindsADeadRelativeLink {
        doc /* The link check shall fail on a relative link of a document to a
             * file that does not exist. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::quality; rationale = "A dead link sends a reader and an agent to a file that is gone."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theLinkCheckFindsADeadRelativeLink by toolchain;

    verification def test_the_link_check_finds_a_dead_relative_link {
        subject tools : Toolchain;
        objective { verify theLinkCheckFindsADeadRelativeLink; }
    }
}
