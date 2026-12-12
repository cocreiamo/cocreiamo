---
id: "2026-12-09-write-the-security-policies"
scope: .
title: "Write the security policies, one per ISO/IEC 27001 theme"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: "copilot / foundations (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "follows a decision of the founder of 2026-12-09; the requirements it adds are named when it is done"
outcome: change
links:
  [
    "architecture/decisions/2026-12-09-security-policies-are-few-short-and-one-per-theme.md",
  ]
touches:
  - "architecture/policies/**"
---

# Write the security policies, one per ISO/IEC 27001 theme

## Description

Decision [security policies are few, short and one per theme](../architecture/decisions/2026-12-09-security-policies-are-few-short-and-one-per-theme.md): write them in English in one dedicated folder, one per theme, each pointing to the requirements and tests that enforce it. Policies with legal or public effect are merged after the founder confirms their summary in the chat.

Acceptance:

1. One short file per theme, in one folder.
2. Each file links the requirements and tests that enforce it and says nothing a test does not enforce.
3. The founder confirmed the summary in the chat before the merge.

## Log

- 2026-12-09T16:00Z opened by copilot / foundations (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
