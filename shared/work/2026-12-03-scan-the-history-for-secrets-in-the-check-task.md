---
type: work-item
state: done
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
closed: "2026-12-03"
priority: normal
satisfies: [checkTaskScansHistoryForCommittedSecrets]
outcome: change
links: []
touches: []
---

# Scan the history for secrets in the check task

## Description

The check task of this repository runs no secret scan, while `cocreiamo/architecture` and `cocreiamo/infrastructure` run one (`skills/using-security-scanners/SKILL.md`, rule 3). Add the scanner to `mise.toml` with its lock entry and a step in the check task, with a test named like the verification and its `_detects_violation` companion, then move the trigger of the requirement to `commit`.

Acceptance: `mise run check` fails on a secret committed in the history of a scratch repository; the pending entry is removed.

Requirement: `requirements/check-task-scans-history-for-committed-secrets.sysml`, not met today, a violation found by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-03T00:00Z done by platform / test-health (sonnet): `gitleaks` 8.30.1 in `mise.toml` and `mise.lock`; the task `mise run secrets:check` (`mise-tasks/secrets/check`) scans every ref of the clone, refuses a shallow or empty history and redacts every value; it is a step of `mise run check`; `tests/test_secrets.py` commits a secret-shaped value, removes it in the next commit and sees the scan fail; the trigger of the requirement is now `commit` and the pending entry is removed. The hosted check already fetches the whole history (`fetch-depth: 0`).
