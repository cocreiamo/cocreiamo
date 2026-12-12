---
id: "2026-12-04-write-security-rules-and-a-register-for-ai-agents"
scope: architecture
title: "DSOMM gap: security rules and a register for the AI agents"
type: work-item
state: open
owner: platform
author: author / architecture-profile-dsomm (sonnet) from cocreiamo
priority: normal
created: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "architecture/compliance/README.md"
  - "work/2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md"
  - "shared/agents/core.md"
  - "work/2026-12-04-write-the-security-case-and-the-test-policy.md"
  - "work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md"
value: 8
time-criticality: 3
risk-reduction: 13
size: 5
---

# DSOMM gap: security rules and a register for the AI agents

## Description

Agents write most of the code, so the rules they load, the register of the agents and the isolation of their sessions are the security of the monorepo. Write a baseline of secure coding rules in a shared skill that agents load by path, one rule set per language and framework (as a section of each technology skill), a threat-model step before a feature with its result as acceptance criteria of the work record, one generated register of the agents (identity, owner, purpose, permissions, connected systems) that joins the charters, the roles and the application manifests, and a rule on the workstation: sessions of the assistant run in a disposable sandbox and never honour the hooks or settings of a repository of unknown origin. The instruction file then says which artefact loads at which step.

Activities of the profile ([`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md)) that this record closes, identified by dimension, sub-dimension, level and the start of the activity id:

- Agentic AI / Guidance / level 1, `51ebc877`: The core instructions carry two security lines (denials, secrets) and no baseline on input handling, output encoding, queries, secret handling and the trust of components.
- Agentic AI / Guidance / level 2, `ac152a8d`: The technology skills state how to use each tool, not how to write it securely; no review after an incident is tied to them.
- Agentic AI / Guidance / level 2, `1caad69c`: No threat model exists yet and the work template has no field for security criteria.
- Agentic AI / Guidance / level 2, `c1f02ad7`: Charters, roles and application manifests exist but no one register joins them, and no check finds an agent that is not in it.
- Agentic AI / Guidance / level 2, `364123db`: It depends on the rules and the threat model that the two work items write; loading is then checked in a sample session.
- Agentic AI / Isolation / level 1, `4debe8ea`: The sessions of the assistant on the workstation are not shown to run in a disposable sandbox.
- Agentic AI / Isolation / level 2, `859c71b6`: No rule forbids a session on the workstation from honouring the hooks and settings of a repository of unknown origin.

Done when the rules, the register and the sandbox rule exist as requirements with verifications, and `mise run check` fails on an agent that is not in the register.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
