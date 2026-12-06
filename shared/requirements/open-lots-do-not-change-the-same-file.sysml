package OpenLotsDoNotChangeTheSameFile {
    private import Shared::*;
    private import Traceability::*;

    requirement openLotsDoNotChangeTheSameFile {
        doc /* The status of the lots shall name every file that two open
             * pull requests of one base branch both change. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-lots-are-large-and-independent-by-files"; }
        @Characteristics { type = RequirementType::functional; rationale = "Two lots that change one file will conflict at merge."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy openLotsDoNotChangeTheSameFile by toolchain;

    verification def test_open_lots_do_not_change_the_same_file {
        subject tools : Toolchain;
        objective { verify openLotsDoNotChangeTheSameFile; }
    }
}
