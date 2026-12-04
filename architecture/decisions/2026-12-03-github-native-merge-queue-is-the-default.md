---
id: "2026-12-03-github-native-merge-queue-is-the-default"
date: "2026-12-03"
decided: "Contradiction C05 is resolved. GitHub's native merge queue is the default. Trunk.io is for possible future private repositories, or when its criterion holds: GitHub's queue cannot carry the volume, or lacks a function that Trunk.io has (read from Trunk.io's documentation), or is not available for the repository."
words: "trunk.io per eventuali repo privati futuri ma default si quella di github nativa o criterio che hai detto"
supersedes: none
applied_in:
  - "strategy/gap-analysis.md"
  - "work/2026-12-03-the-private-repository-rogita-has-no-github-merge-queue-on-team.md"
recorded_by: copilot
---

Verified before writing: GitHub's native merge queue is not available for private repositories on the GitHub Team plan. The announcement of its general availability says: "Merge queue is available on private and public repos on the GitHub Enterprise Cloud plan and all public repos owned by organizations" (<https://blog.github.com/changelog/2023-07-12-pull-request-merge-queue-is-now-generally-available/>, read 2026-12-03). Team is not listed. The current pages of docs.github.com that I read (managing a merge queue, about protected branches) do not restate availability, so the source is the 2023 announcement and the plan page of GitHub should be read again before a purchase. The repository `rogita` is private, so the criterion already holds for it: [the work item](../../work/2026-12-03-the-private-repository-rogita-has-no-github-merge-queue-on-team.md) says what follows.

The public repositories of the organization have the native queue. Trunk.io is on the list of [`strategy/allowed-providers.md`](../strategy/allowed-providers.md).
