package CommitCarriesAuthoredByTrailer {
    private import Shared::*;
    private import Traceability::*;

    requirement commitCarriesAuthoredByTrailer {
        doc /* Every commit of a pull request shall carry exactly one trailer
             * that names its agent and model: Authored-By with the run, for
             * an agent acting alone, or Assisted-By, for a commit of the
             * developer made with the help of a copilot. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Every commit must name its agent and model so the work can be traced."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy commitCarriesAuthoredByTrailer by toolchain;

    verification def test_commit_carries_authored_by_trailer {
        subject tools : Toolchain;
        objective { verify commitCarriesAuthoredByTrailer; }
    }
}
