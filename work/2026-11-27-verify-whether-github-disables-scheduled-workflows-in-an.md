---
id: "2026-11-27-verify-whether-github-disables-scheduled-workflows-in-an"
scope: infrastructure
title: "Verify whether GitHub disables scheduled workflows in an inactive public repository"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: "2026-11-27"
origin: GitHub issue cocreiamo/infrastructure#7
labels: []
satisfies: none
satisfies-reason: "A spike whose answer is a record; the activity it found is kept by the updates, which ADR 0010 states."
---

# Verify whether GitHub disables scheduled workflows in an inactive public repository

## Issue body (2026-11-27, founder)

ADR 0010: the drift check is a scheduled workflow. From memory, GitHub disables scheduled workflows of a public repository after 60 days without activity. Verify, and decide what keeps the check alive.

## Comments

### 2026-11-27, founder

Confirmed on 2026-11-27 in GitHub's documentation: in a public repository, scheduled workflows are disabled automatically after 60 days without repository activity, and are enabled again from the Actions tab. Renovate's merged pull requests are the activity; the case is a row of docs/runbooks/upkeep.md. Recorded in ADR-0010.

Closed on 2026-11-27 (done).
