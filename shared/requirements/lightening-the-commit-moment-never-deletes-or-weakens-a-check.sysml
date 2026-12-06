package LighteningTheCommitMomentNeverDeletesOrWeakensACheck {
    private import Shared::*;
    private import Traceability::*;

    requirement lighteningTheCommitMomentNeverDeletesOrWeakensACheck {
        doc /* A change that lightens the commit moment shall move a test to the moment it belongs to and never delete or weaken a check. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-running-tests-standard"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A check that disappears to save time leaves its rule unchecked."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy lighteningTheCommitMomentNeverDeletesOrWeakensACheck by toolchain;

    verification def test_lightening_the_commit_moment_never_deletes_or_weakens_a_check {
        subject tools : Toolchain;
        objective { verify lighteningTheCommitMomentNeverDeletesOrWeakensACheck; }
    }
}
