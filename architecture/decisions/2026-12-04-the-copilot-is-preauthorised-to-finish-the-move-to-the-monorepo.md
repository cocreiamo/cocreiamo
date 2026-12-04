---
id: "2026-12-04-the-copilot-is-preauthorised-to-finish-the-move-to-the-monorepo"
date: "2026-12-04"
decided: "The founder preauthorises the copilot to do, without asking again, what is needed to finish the move to the monorepo as agreed on 2026-12-04: merge the open pull requests when green; run the plan and approve and run the apply of the pipeline from the monorepo; move Renovate, its Environment and the secrets of its App to the monorepo; remove the old infrastructure repository from the federation with a second bootstrap apply; turn on secret scanning of the monorepo; delete the old repositories sites, build-cache, status, publish and cocreiamo-www once the monorepo is green, and the old infrastructure repository once the pipeline runs from the monorepo and Renovate has moved. A plan that destroys anything other than what this list names still goes to the founder."
words: "non chiedermi apply o autorizzazioni ti preautorizzo ciò che serve per fare ciò che abbiamo detto. / si accendi secret scanning. si cancellale definitivamente."
supersedes: none
alternatives:
  - "Ask the founder at each apply and each deletion: not chosen, the founder wants the night used and the steps were agreed one by one."
authorises:
  - "apply-live:infrastructure"
  - "settings:secret-scanning"
  - "delete:old-repositories"
scope: "the move of cocreiamo to the monorepo: the repositories cocreiamo, infrastructure, sites, build-cache, status, publish and cocreiamo-www of the organization"
class: "merges of green pull requests, applies of the pipeline and of the bootstrap with no destroy beyond the agreed list, moving Renovate and its secrets, turning on secret scanning, deleting the listed repositories"
end: "event: the old infrastructure repository is deleted"
applied_in:
  - "infrastructure/repositories.json"
  - "infrastructure/source-control/rules.tf"
  - "infrastructure/source-control/organization.tf"
recorded_by: copilot
---

undo: a merge is reverted by a new pull request; an apply by a later apply; secret scanning is turned off in the settings. one-way: the deletion of a repository.
