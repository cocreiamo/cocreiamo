---
id: "2026-12-11-every-test-is-hermetic"
date: "2026-12-11"
decided: "Every test is hermetic: it runs in the sandbox of Bazel and reads only the inputs its target declares. An audit lists every test that is not, with what it reads, its fix and its effort; a check refuses a test outside Bazel or tagged to escape the sandbox, and the current exceptions are a register that may only shrink."
words: "«Test ermetici avvia audit (per me obbligatori sono)»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the tests that read the whole tree outside Bazel, run by vitest on the machine in the whole-tree jobs: not chosen, they read git, the clock and the tools of the machine, so their result is not cached, they run on every change and they fail by the machine."
  - "Mark the tests that cannot yet be hermetic with a tag of Bazel (local, no-sandbox) and run them in Bazel anyway: not chosen, a tag that escapes the sandbox hides the exception in a BUILD file; the register names each with its fix and can only shrink."
applied_in:
  - "shared/requirements/every-test-runs-in-the-sandbox-with-declared-inputs.sysml"
  - "shared/tools/src/lib/hermetic-tests.ts and shared/tools/tests/repository/hermetic-tests.test.ts: the check"
  - "shared/tests/not-hermetic.toml: the register of the exceptions, which is the audit"
  - "shared/bazel/node.bzl: the target repository_test, which runs the tests of tests/repository/ with the whole tree declared"
recorded_by: copilot
---

The words were said in Italian on 2026-12-11, when the founder started the audit of the tests that are not hermetic; "obbligatori" means mandatory.

## Decision

1. **Every test runs in the sandbox of Bazel with declared inputs** (`everyTestRunsInTheSandboxWithDeclaredInputs`). A test that reads the whole tree declares it: it lives in `tests/repository/` of its package and the target `repository_test` declares the files of every package.
2. **The exceptions are a register that may only shrink**, `shared/tests/not-hermetic.toml`: each names the test, what it reads (git, a tool of the machine, the clock, the network), the fix and the effort. Its ceiling equals the number of its entries.
3. **The tests of `tests/tree/` are the exceptions that remain**; the whole-tree jobs of CI run only them, and every other test runs in the affected job of Bazel.

## Consequences

A test that reads the whole tree reruns on every change, as before, but in the sandbox: it can no longer read a file the tree does not hold, a tool of the machine or the user's home. The remaining exceptions are fixed by pinning git, cue and the linters as hermetic binaries of Bazel and by listing the files from the declared tree instead of git.

## Undo

A later decision supersedes this one; the requirement, the check and the register are removed together.
