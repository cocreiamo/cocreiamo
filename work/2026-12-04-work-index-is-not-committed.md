---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
created: "2026-12-04"
priority: normal
scope: .
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["architecture/strategy/parallelism-audit.md"]
touches: ["work/INDEX.md", "mise.toml", "shared/skills/running-a-lot/SKILL.md"]
value: 3
time-criticality: 3
risk-reduction: 2
size: 2
---

# Stop committing work/INDEX.md; generate it at integration

## Description

Findings 4 and 8 of the audit. The index changed in 17 of 169 commits and `work:index:check` forces every branch that adds a record to commit it, against rule 2 of running-a-lot. Needs the decision of the founder: generate it at integration or print it on demand. Also derive the CHECKS register of test_model.py and the file lists of pytest_suite so that a new check edits only its own file.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
- 2026-12-09T12:00Z platform / stabilise-work-records (sonnet) from cocreiamo: verified in the files: `work/INDEX.md` is absent, `work:index:check` (`index_faults` in `shared/mise-tasks/work/work_tool.py`, tested in `shared/tests/test_work.py`) fails a committed one, and `work:index` is described as generated where it is read. Not closed: the second part (derive the `CHECKS` register of `shared/tests/test_model.py` so that a new check edits only its own file) is still a hand-written dictionary. Left: derive it, or split it into its own record, then close.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. work/INDEX.md absent, shared/requirements/work-index-equals-generator-output.sysml; the test_model.py CHECKS register no longer exists (no Python)
