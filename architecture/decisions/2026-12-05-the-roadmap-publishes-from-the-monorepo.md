---
id: "2026-12-05-the-roadmap-publishes-from-the-monorepo"
date: "2026-12-05"
decided: "The Environment that publishes the product's roadmap site moves to the monorepo, named publish-roadmap, so that its storage keys never reach the mirror cocreiamo/anima; the site stays served as it is. The session adds cocreiamo/anima to the installation of the App cocreiamo-updates through the founder's browser. The archived forks terraform-provider-github and opentelemetry-js are saved locally and deleted; dpv is kept."
words: '«si ok [the move of the roadmap Environment to the monorepo].si ok "App cocreiamo-updates:".ok [the deletion of the forks terraform-provider-github and opentelemetry-js] ma tieni dpv. fai tu con chrome.»'
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Leave the Environment where the plan would recreate it, in the mirror: not chosen, the mirror is written by an App and its storage keys would sit where nobody uses them."
  - "Keep the fork terraform-provider-github: not chosen, the code uses the official provider from the registry and never the fork."
applied_in:
  - "infrastructure/cells/mellow-river/inputs.enc.yaml"
  - "infrastructure/configured-by-hand.yaml"
recorded_by: copilot
---

## Context

Deleting the old repository of the product removed the Environment from which the roadmap site was published; the next plan would have created it again in the new mirror.

## Decision

1. The roadmap site's Environment is `publish-roadmap` in the monorepo; the stale identifier that adopted the old deployment policy leaves the inputs.
2. The session adds `cocreiamo/anima` to the installation of `cocreiamo-updates` in the founder's browser.
3. The archived forks `terraform-provider-github` and `opentelemetry-js` (now a snapshot in `third_party/`) are saved locally and deleted; `dpv` is kept.

## Consequences

The roadmap is published again only by a workflow of the monorepo that names `publish-roadmap`. Undo: the inputs can name another repository again; the deleted forks can be restored within the platform's window and are in the local copy.
