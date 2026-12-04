---
id: "2026-12-03-one-macro-pull-request-per-repository-three-agents-in-parallel"
date: "2026-12-03"
decided: "Each repository is changed by one macro pull request, and three agents work in parallel. The merge order is infrastructure (apply), then .github, then architecture, which carries the final bump of the shared pin."
source: "the copilot, 2026-12-03, to be reviewed by the founder"
supersedes: none
applied_in:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
recorded_by: copilot
---

The founder proposed the shape on the evening of 2026-12-03. The proposal is in the founder's session notes without verbatim words, so the record carries the copilot as source and waits for the founder's review.

## What is decided

- One macro pull request per repository.
- Three agents in parallel, one for each of infrastructure, .github and architecture.
- Merge order: infrastructure first (it is applied), then .github, then architecture, whose pull request carries the last bump of the shared pin.

Later the public monorepo ([record](2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md)) removes the shared pin altogether.
