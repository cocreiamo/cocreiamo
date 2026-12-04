---
id: "2026-12-04-the-old-repositories-leave-the-code-before-they-are-deleted"
date: "2026-12-04"
decided: "Before the repositories build-cache, cocreiamo-www, publish, sites and status are deleted, they leave the code: their entries in repositories.json, their main rulesets in source-control, the single-branch ruleset of publish, and the list of repositories the token of Renovate reaches. They were adopted, never created by the code, so no github_repository resource holds them; a ruleset of a deleted repository is dropped from the state at the next refresh. The requirement aRepositoryThatPublishesHasOneBranch and its test retire with publish: what is released is now released from the monorepo, which has many branches, and the gate that keeps a release from a branch is the Environment that only the default branch enters (acting-credentials-live-where-only-the-default-branch-enters). The repositories are deleted after this change is merged."
words: "si cancellale definitivamente"
supersedes: none
alternatives:
  - "Delete the repositories first and leave the code: not chosen, the next apply would try to write rulesets and merge settings on repositories that no longer exist."
  - "Keep the single-branch requirement with an empty set: not chosen, a check over nothing proves nothing."
authorises: []
scope: ""
class: ""
applied_in:
  - "infrastructure/repositories.json"
  - "infrastructure/source-control/rules.tf"
  - ".github/workflows/updates.yml"
recorded_by: copilot
---

Carries out the deletion preauthorised in 2026-12-04-the-copilot-is-preauthorised-to-finish-the-move-to-the-monorepo.

undo: the entries come back from the history of this repository; a deleted repository does not.
