---
id: "2026-12-03-dotgithub-applies-the-decisions-on-the-contradictions"
scope: architecture
title: "dotgithub applies the decisions on the contradictions"
type: work-item
state: done
closed: "2026-12-04"
owner: platform
author: author / architecture-contradictions (sonnet)
priority: low
created: "2026-12-03"
satisfies: [contradictionsResolvedOneByOne]
links:
  - "strategy/gap-analysis.md"
  - "decisions/2026-12-03-main-and-main-green-follow-the-vision-text.md"
  - "decisions/2026-12-03-status-portal-and-no-backstage.md"
  - "work/2026-12-03-glossary-takes-the-terms-of-decision-38-and-ai-assistant.md"
---

# dotgithub applies the decisions on the contradictions

## Description

In `cocreiamo/.github`, one pass:

- delete the skill `using-upptime` (contradiction C17);
- change the rule of `verifying-in-the-merge-queue` and the greenfield exception: fast checks toward main, the full suite once at promotion to main-green (C06);
- the glossary takes the terms of the tenancy decisions and the factory-agents and actors wording of C13 ([the glossary item](2026-12-03-glossary-takes-the-terms-of-decision-38-and-ai-assistant.md));
- principle on open technology points to `strategy/allowed-providers.md` of architecture (C23 to C25).

Done when each is merged in `.github` and `mise run check` passes there.

## Log

- 2026-12-03, author / architecture-contradictions (sonnet) from architecture: created from the resolution of the contradictions (strategy/gap-analysis.md).
- 2026-12-04T12:00Z done by copilot / branch-governance (sonnet) from cocreiamo: the pointer to the list of allowed providers is rule 17 of skills/designing (open technology first, principle P7); using-upptime is gone from the skills; the rule of verifying-in-the-merge-queue follows C06 and now speaks of the green refs; the glossary item is its own record.
