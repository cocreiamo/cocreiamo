package EveryTestRunsInTheSandboxWithDeclaredInputs {
    private import Shared::*;
    private import Traceability::*;

    requirement everyTestRunsInTheSandboxWithDeclaredInputs {
        doc /* Every test shall run in the sandbox of Bazel and read only the
             * inputs its target declares: every test file lies inside a Bazel
             * test target, and no Bazel file carries a tag that takes a
             * test out of the sandbox, off the rule against the network or out of
             * the cache. The tests that do not yet meet this are listed in
             * shared/tests/not-hermetic.toml, each with what it reads, its fix
             * and its effort; the register has a ceiling that equals the number
             * of its entries, so an entry is removed with its fix and the ceiling
             * is lowered in the same change. The check finds a test file of a
             * folder tests/tree/ or of a package that declares no test, and the
             * tags of the Bazel files; it does not see a test inside the sandbox
             * that reads the clock or runs a tool that the sandbox lets through,
             * which the register records as unseen, and a change that raises the
             * ceiling is for the reviewer to refuse. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-every-test-is-hermetic"; }
        @Characteristics { type = RequirementType::quality; rationale = "A test that reads what it does not declare passes or fails by the machine and the day: it cannot be cached, slows the merge queue and fails without a change."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy everyTestRunsInTheSandboxWithDeclaredInputs by toolchain;

    verification def test_every_test_runs_in_the_sandbox_with_declared_inputs {
        subject tools : Toolchain;
        objective { verify everyTestRunsInTheSandboxWithDeclaredInputs; }
    }
}
