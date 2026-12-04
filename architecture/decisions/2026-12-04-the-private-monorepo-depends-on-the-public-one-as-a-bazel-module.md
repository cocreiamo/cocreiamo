---
id: "2026-12-04-the-private-monorepo-depends-on-the-public-one-as-a-bazel-module"
date: "2026-12-04"
decided: "The private monorepo reuses the public one as an upstream dependency: it declares the public monorepo as a Bazel module pinned to a commit (bazel_dep with git_override), and so reuses its rules, macros, traceability, matrix, checks and OpenTofu modules without copying them; the tools already take their root as an argument and run on the private tree. Locally the two checkouts stay side by side, and the private one points at the local copy of the public one (local_path_override). The public monorepo contains nothing of the private one: no submodule, no ignored folder inside it."
words: "si va bene [the recommendation: dependency upstream, with Bazel] cosi come dici tu."
supersedes: none
alternatives:
  - "The private monorepo as a git submodule inside the public one: not chosen, tools that scan the whole tree of the public monorepo (the index of records, the matrix, generated files) could write private content into public files, and .gitmodules would publish the address and commit of the private repository."
  - "A private overlay checkout ignored by git inside the public one, as Chromium's src-internal: not chosen, every public tool would need an exclusion forever, a permanent risk of a leak for a convenience the upstream dependency already gives."
authorises:
  - "change:private-monorepo-build"
scope: "the private monorepo cocreiamo-private and how it reuses the public monorepo cocreiamo"
class: "the Bazel module declaration of the private monorepo and the local override; the move of the client tenants builds on it"
end: "event: a later decision on how the private monorepo is built"
applied_in:
  - "work/2026-12-04-move-the-client-tenants-to-the-private-monorepo.md"
recorded_by: copilot
---

undo: a later decision; the private monorepo drops the module dependency.
