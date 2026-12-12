package TypedCodeAndCueAreCheckedAtTheCommitMoment {
    private import Shared::*;
    private import Traceability::*;

    requirement typedCodeAndCueAreCheckedAtTheCommitMoment {
        doc /* The commit moment of the monorepo shall run, and fail on any
             * failure of, the type check in strict mode (the Bazel test of the
             * TypeScript of each package, run by its Bazel tests), the lint of the
             * TypeScript, the format and the evaluation of every CUE package,
             * the validation of the configuration files against their JSON
             * Schemas and the tests of the typed code. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-yaml-and-hcl-are-wiring-logic-is-typed"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Logic written in TypeScript and wiring written in CUE are verified by the compiler and the tests only if the commit moment runs them."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy typedCodeAndCueAreCheckedAtTheCommitMoment by toolchain;

    verification def test_typed_code_and_cue_are_checked_at_the_commit_moment {
        subject tools : Toolchain;
        objective { verify typedCodeAndCueAreCheckedAtTheCommitMoment; }
    }
}
