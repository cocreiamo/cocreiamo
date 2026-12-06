package LanguageRuntimesHaveOneVersionEverywhere {
    private import Shared::*;
    private import Traceability::*;

    requirement languageRuntimesHaveOneVersionEverywhere {
        doc /* The runtime of each language shall have the same exact version
             * in the task runner, the version file and the build toolchain. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Two versions of a runtime give a check that passes in one place and fails in another."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy languageRuntimesHaveOneVersionEverywhere by toolchain;

    verification def test_language_runtimes_have_one_version_everywhere {
        subject tools : Toolchain;
        objective { verify languageRuntimesHaveOneVersionEverywhere; }
    }
}
