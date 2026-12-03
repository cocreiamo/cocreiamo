---
id: "2026-11-27-verify-that-the-plan-environment-can-serve-both-pull"
scope: infrastructure
title: "Verify that the plan Environment can serve both pull requests and the drift check"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: "2026-11-27"
origin: GitHub issue cocreiamo/infrastructure#3
labels: []
satisfies: none
satisfies-reason: "A spike whose answer is a record; no requirement is built from it."
---

# Verify that the plan Environment can serve both pull requests and the drift check

## Issue body (2026-11-27, founder)

ADR 0006: the `plan` identity is used by pull requests and by the scheduled drift check. Verify how GitHub Environment branch rules apply to both without widening who can obtain the identity.

## Comments

### 2026-11-27, founder

Verified on 2026-11-27 (secondary sources agree; to confirm by printing the claims of a real token in the bootstrap): a job that names an Environment has the subject `repo:<owner>/<repository>:environment:<name>` whatever started it, with no ref in it. So one `plan` identity serves pull requests and the scheduled check, and `apply` is restricted to `main` by the Environment's branch rule and by the `ref` claim. Recorded in ADR-0006.

Closed on 2026-11-27 (done).
