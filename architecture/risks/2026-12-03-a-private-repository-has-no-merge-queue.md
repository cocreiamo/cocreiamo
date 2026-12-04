---
id: "2026-12-03-a-private-repository-has-no-merge-queue"
title: "A private repository has no merge queue on the current plan"
type: risk
state: open
owner: platform
created: "2026-12-03"
links:
  - "work/2026-12-03-the-private-repository-rogita-has-no-github-merge-queue-on-team.md"
  - "decisions/2026-12-03-github-native-merge-queue-is-the-default.md"
---

# A private repository has no merge queue on the current plan

## Risk

GitHub's native merge queue is not available for private repositories on the Team plan; the first product repository is private ([record](../decisions/2026-12-03-github-native-merge-queue-is-the-default.md)). Without a queue, main is protected by the pull request and the required checks only, and the fast and the full checks of the two speeds do not run in the way the vision describes.

## Impact and likelihood

Impact low, likelihood high: Trunk.io is the decided queue for private repositories. Approved by the founder, 2026-12-03 evening («si»).

## Treatment plan

Set up the queue that the decision allows for that repository when it needs one, and re-read the plan page first ([`the work item`](../../work/2026-12-03-the-private-repository-rogita-has-no-github-merge-queue-on-team.md)); the founder approves any purchase.

## Review

Whether the treatment worked is reviewed in the cycle of the register ([`README.md`](README.md)): to confirm by the founder.
