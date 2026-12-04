---
id: "2026-12-04-the-main-branch-of-the-public-monorepo-is-protected"
date: "2026-12-04"
decided: "The rule of the main branch of the public monorepo is enforced: a pull request, the one required check of its CI, the merge queue, squash merges, signed commits, no force push or deletion; the copilot merges through the queue."
words: "«si come consigli» to «Proteggere il ramo principale del monorepo pubblico … GitHub prova ogni modifica insieme a quelle già entrate e la fa entrare solo se tutto funziona. Consiglio sì.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the rule disabled and merge by hand: not chosen, on 2026-12-04 three pull requests green alone made main red together, which the queue prevents."
applied_in:
  - "infrastructure/source-control/rules.tf"
recorded_by: copilot
---

## Context

Line 1 of [`the decision request of the night backlog triage`](../../work/2026-12-04-decision-request-the-doubtful-cases-of-the-night-backlog-triage.md) proposed to enable the rule, written in source-control and disabled while the monorepo waited for its history. Pull request #16 removed the repository from the waiting list; its apply waited for this answer.

## Decision

The rule is enforced from the apply of the merge of pull request #16, approved on 2026-12-04 after this answer.

## Consequences

Every change to main is a pull request that passes `required` in the merge queue, tested on top of the changes queued before it. Line 8 of the same request (no Renovate automerge until line 1) can now be decided on its own.
