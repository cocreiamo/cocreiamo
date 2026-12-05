---
id: "2026-12-05-the-answers-of-the-night"
date: "2026-12-05"
decided: "Yes to the seven questions of the night: the archived repository's rules leave the code in two applies; the client sites are built and deployed from the private monorepo, which feeds the client repositories through the mirror; the personal site reports to the status page; the private monorepo uses the shared tools pinned to a version; privacy requests go to info@cocreiamo.com; the issue triage procedure is removed; the tree-wide tests of shared/ run for the changes of the files they read."
words: '«si a tutto. indirizzo email per ora uno di quelli che abbiamo o un alias workspace.si "1. Un sì al piano delle regole del repository archiviato. Faccio il merge della #54, approvo i due spostamenti, poi preparo il secondo passo."»'
supersedes: "2026-11-29-an-issue-is-intake-a-task-is-a-commitment"
authorises: []
scope: ""
alternatives:
  - "A new Workspace alias for privacy requests: not chosen for now, info@cocreiamo.com is already the address of the legal pages of the site; the founder allowed either."
  - "Keep the issue triage procedure: not chosen, issues are off in the repositories of the organization and work is tracked in work records."
applied_in:
  - "PRIVACY.md"
  - "shared/skills/using-renovate/SKILL.md"
  - "infrastructure/docs/runbooks/leaked-credential.md"
recorded_by: copilot
---

## Context

At the end of the night the copilot asked the founder seven yes-or-no questions, each with one recommendation, and the address that replaces the issue tracker as the channel of privacy requests.

## Decision

1. The rule and the team access of the archived personal-site repository leave the code in two applies, each approved by the founder on its plan: first moved into resources of their own, then forgotten with removed blocks, nothing destroyed on the platform.
2. The client sites are edited only in the private monorepo. The client repositories stay, because the hosting server is a clone of each and pulls it; the mirror makes each client repository a copy of its folder, the deploy runs from the private monorepo, and the old deploy is removed from the client repository at the cut-over, so nothing deploys twice. One client first, the other after a check; nothing is switched on before its step.
3. The personal site reports to the status page from the private monorepo.
4. The private monorepo uses the shared tools of this repository, pinned to a version.
5. Privacy requests are written to info@cocreiamo.com.
6. The issue triage procedure is removed; its rule on update proposals moves to the Renovate skill.
7. The tests of `shared/` that read the whole tree run for the changes of the files they read.

## Consequences

The privacy notice no longer sends anyone to a closed issue tracker. Each switch of the client move is a step of its plan, taken in order.
