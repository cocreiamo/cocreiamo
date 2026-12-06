package LotsStatusListsFailingChecks {
    private import Shared::*;
    private import Traceability::*;

    requirement lotsStatusListsFailingChecks {
        doc /* The status of the lots shall list, for every open pull
             * request, its state, the state of its checks on the
             * hosting platform, each failing check with its link, and
             * its verdict, read only from the status of its current
             * head commit: a lot whose head has no verdict is shown as
             * not judged. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-lots-are-large-and-independent-by-files"; }
        @Characteristics { type = RequirementType::functional; rationale = "The status must show why a pull request is not ready."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy lotsStatusListsFailingChecks by toolchain;

    verification def test_lots_status_lists_failing_checks {
        subject tools : Toolchain;
        objective { verify lotsStatusListsFailingChecks; }
    }
}
