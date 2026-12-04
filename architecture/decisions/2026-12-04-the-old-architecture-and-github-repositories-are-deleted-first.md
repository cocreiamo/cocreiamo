---
id: "2026-12-04-the-old-architecture-and-github-repositories-are-deleted-first"
date: "2026-12-04"
decided: "The old architecture repository is deleted at once and the old .github repository right after its open pull request with two skills is carried into shared/; the old infrastructure repository is deleted only after the pipeline runs from the monorepo and its last two pull requests are carried over."
words: "si confermo fai come consigli"
supersedes: none
alternatives:
  - "Delete all three at once: not chosen, the infrastructure repository holds the only pipeline the platforms trust today."
  - "Keep .github until the anima repository stops using it as a submodule: not chosen, anima is frozen and its broken CI is accepted."
applied_in:
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
recorded_by: copilot
---

## What is decided

The copilot recommended the order and the founder confirmed it:

- `cocreiamo/architecture`: its last pull request is the content imported into `architecture/`; deleted on 2026-12-04.
- `cocreiamo/.github`: its content is `shared/`; the two skills of its open pull request 37 were carried into `shared/skills/` first; deleted on 2026-12-04. The organization profile page goes with it, as already decided. The anima repository loses its `shared/` submodule; anima is frozen.
- `cocreiamo/infrastructure`: kept until the pipeline trust has moved to the monorepo and its pull requests 151 and 152 are carried into `infrastructure/`.

A deleted repository can be restored by an owner of the organization for 90 days.

undo: restore the repository from the organization settings within 90 days.
