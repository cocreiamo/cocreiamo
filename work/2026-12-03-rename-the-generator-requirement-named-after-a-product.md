---
type: work-item
state: done
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
closed: "2026-12-03"
priority: normal
satisfies: [aNameSaysItsRoleAndNeverTheProduct]
outcome: change
links: []
touches: []
---

# Rename the generator requirement named after a product

## Description

The requirement `generatorMapsSourcesToClaudeCode`, its file, its verification and its tests name a tool, against rule 2 of `requirements/requirements-model.md` and the decision that the agent system is vendor-neutral. Rename it to say the role (for example `generatorMapsSourcesToTheAgentTool`) in one change: the requirement, the file, the verification, both tests, the list of checks in `tests/test_model.py` and any citation. Not done with the generator change of the day because both touch the same test file.

Acceptance: no requirement name or file name holds a product or tool name; `mise run check` passes.

Requirement: `requirements/a-name-says-its-role-and-never-the-product.sysml`, not met today, a violation found by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-03T00:00Z done: renamed to `generatorMapsSourcesToTheAgentTool` (requirement, file, verification, both tests, the list of checks); the generator now refuses a retired role (pull request 71), so the two changes no longer touch the same file apart
