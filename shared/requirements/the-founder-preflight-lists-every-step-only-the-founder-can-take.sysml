package TheFounderPreflightListsEveryStepOnlyTheFounderCanTake {
    private import Shared::*;
    private import Traceability::*;

    requirement theFounderPreflightListsEveryStepOnlyTheFounderCanTake {
        doc /* The founder preflight shall list, in one output, each step that only the founder can
             * take, each with the one command that takes it: an expired sign-in of the cloud
             * command line, a bootstrap plan that is not empty or that fails, each run that waits
             * for the approval of an Environment, each open work record labelled waiting-founder
             * and each open work record labelled founder-browser; and it shall say in one line
             * that nothing waits when the list is empty. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-flow-is-measured-daily-against-targets"; }
        @Characteristics { type = RequirementType::functional; rationale = "Steps only the founder can take were found one at a time, when a lane stopped on them."; }
        frame FounderHasALowCognitiveLoad::founderHasALowCognitiveLoad;
        subject tools : Toolchain;
    }

    satisfy theFounderPreflightListsEveryStepOnlyTheFounderCanTake by toolchain;

    verification def test_the_founder_preflight_lists_every_step_only_the_founder_can_take {
        subject tools : Toolchain;
        objective { verify theFounderPreflightListsEveryStepOnlyTheFounderCanTake; }
    }
}
