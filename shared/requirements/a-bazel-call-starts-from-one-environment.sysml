package ABazelCallStartsFromOneEnvironment {
    private import Shared::*;
    private import Traceability::*;

    requirement aBazelCallStartsFromOneEnvironment {
        doc /* A call of Bazel shall start from the environment the pinned tools
             * define: the Java of the build is the one the root configuration
             * pins and exports, the server releases its memory after a stated
             * idle time, and no startup option names a path of one machine. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-ci-and-checks-run-in-parallel-and-generated-files-are-not-committed"; }
        @Characteristics { type = RequirementType::quality; rationale = "A call from another environment starts another server, which costs memory and time and fails with an environmental error."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aBazelCallStartsFromOneEnvironment by toolchain;

    verification def test_a_bazel_call_starts_from_one_environment {
        subject tools : Toolchain;
        objective { verify aBazelCallStartsFromOneEnvironment; }
    }
}
