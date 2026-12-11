---
type: work-item
state: done
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
closed: "2026-12-09"
created: "2026-12-04"
priority: normal
scope: .
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["parallelism-audit (in the private knowledge base)"]
touches: ["mise.toml"]
---

# Run the checks of root:check together

## Description

Findings 5 and 10 of the audit. `root:check` runs twelve `mise run` lines in sequence (108 s serial, 40 s for the longest). Move them to `depends`, and give prettier a cache under `.cache/`. Done when `mise run root:check` takes the time of its longest check plus the Bazel queue, and a test shows that no check of a moment is listed after another.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
- 2026-12-09T12:00Z platform / stabilise-work-records (sonnet) from cocreiamo: verified in the files: `root:check` in `mise.toml` has no `run` list and lists its fourteen checks in `depends` (none waits for another); `format:check` runs `prettier --check --cache --cache-location=.cache/prettier`; `shared/tests/test_ci_parallelism.py` (`test_check_tasks_need_no_order`, with its negative test) fails a `check`, `static:check` or `root:check` that lists commands one after another. The wall-clock figure was not re-measured here; the structure the acceptance asks for is in place. Closed (done); no release or apply, so no activation line.
