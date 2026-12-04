---
id: "2026-12-03-glossary-takes-the-terms-of-decision-38-and-ai-assistant"
scope: architecture
title: "GLOSSARY.md of .github takes the terms of decision 38 and AI assistant"
type: work-item
state: done
closed: "2026-12-04"
owner: platform
author: author / architecture-vision (sonnet)
priority: low
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "decisions/2026-12-03-control-plane-platform-tenant-subtenant-organization.md"
  - "decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md"
  - "work/2026-12-03-contradictions-between-the-vision-text-and-todays-state.md"
---

# GLOSSARY.md of .github takes the terms of decision 38 and AI assistant

## Description

`GLOSSARY.md` of `cocreiamo/.github` must take the terms of [decision 38](../architecture/decisions/2026-12-03-control-plane-platform-tenant-subtenant-organization.md): control plane, platform, tenant (a brand), subtenant (a customer of a brand) and Organization (only Cocreiamo as a company and its GitHub organization). It must also define "AI assistant", with "copilot" as a synonym, and take from [the tenancy record](../architecture/decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md) the term tenant zero (`cocreiamo`) and the rule that the subtenants of a brand are never public.

Done when the glossary of `.github` has those entries, in the cleanup pass of `.github`, and no file of the organization uses Organization for a brand.

## Log

- 2026-12-03, author / architecture-vision (sonnet) from architecture: created from the founder's «si ok» on the terms; the glossary is not edited here because it is in `.github`.
- 2026-12-03, author / architecture-tenancy (sonnet) from architecture: the glossary also takes tenant zero and the rule that subtenants are never public (decision 43).
- 2026-12-04T12:00Z done by copilot / parent-session (opus): All terms present
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: every term is in shared/GLOSSARY.md
