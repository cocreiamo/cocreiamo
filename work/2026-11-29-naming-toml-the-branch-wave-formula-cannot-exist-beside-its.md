---
id: "2026-11-29-naming-toml-the-branch-wave-formula-cannot-exist-beside-its"
scope: shared
title: "naming.toml: the branch-wave formula cannot exist beside its integration branch, and integration branches have no class"
type: problem-report
state: open
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: null
origin: GitHub issue cocreiamo/.github#16
labels: []
---

# naming.toml: the branch-wave formula cannot exist beside its integration branch, and integration branches have no class

## Issue body (2026-11-29, founder)

Found on 2026-11-29 while the platform prepared a ruleset for integration branches.

1. The class `branch-wave` has the grammar `<integration branch>/w<wave number>-<slug>` (example `kickoff-restructure/w1-duration`). A branch named `a/b` cannot exist in a repository that has a branch named `a`: the version-control system stores branch names as paths. So no branch of this class can be created while its integration branch exists. The product repository's lot branches use another form today and are reported as in no class.

2. There is no class for the integration branch of a wave itself, so a ruleset cannot be given a pattern from the register.

Proposal, to be decided by the platform team: a class for integration branches under one prefix (for example `integration/<slug>`), and a form for a lot's branch that does not nest under it (for example `lot/<integration slug>-<slug>`); existing names recorded as legacy with their end.

Also to record as a learning: a formula was accepted with an example that cannot be created; a formula's example should be proven creatable where its class is discovered live.
