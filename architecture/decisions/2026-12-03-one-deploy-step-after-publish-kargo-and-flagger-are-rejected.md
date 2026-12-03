---
id: "2026-12-03-one-deploy-step-after-publish-kargo-and-flagger-are-rejected"
date: "2026-12-03"
decided: "Contradiction C07 is resolved. After publish there is one deploy step: the server pulls the image by digest and restarts (Podman auto-update). Kargo and Flagger are rejected alternatives. Kargo may come back when there are at least two environments, Flagger when automatic rollback driven by metrics is needed, that is when there are enough users to measure."
words: "si esatto"
supersedes: none
applied_in:
  - "strategy/gap-analysis.md"
recorded_by: copilot
---

The criteria are the founder's confirmed reading of the recommendation.
