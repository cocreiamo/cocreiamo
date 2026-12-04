---
id: "2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically"
date: "2026-12-04"
decided: "The whole monorepo builds and tests with Bazel, hermetically: Bazel fetches every toolchain and tool by exact version and checksum, every action runs in the sandbox without network, and mise only installs bazelisk and the tools a person runs by hand. third_party/ keeps the builds of its upstreams. This replaces 'Bazel inside Anima; each vertical repository uses mise and the tools of its language' of decision 2026-12-03-delivery-names-build-tools-and-security-checks (C10)."
words: "VOGLIO BAZEL E TUTTO MONOREPO ERMETICO"
supersedes: "2026-12-03-delivery-names-build-tools-and-security-checks"
alternatives:
  - "Bazel inside Anima only, mise and the tools of each language elsewhere: the earlier decision, replaced."
applied_in:
  - "MODULE.bazel"
  - ".bazelrc"
  - "work/2026-12-04-move-every-check-of-the-monorepo-into-bazel.md"
recorded_by: copilot
---

The founder had asked for it before; the copilot had kept Bazel inside Anima only.
