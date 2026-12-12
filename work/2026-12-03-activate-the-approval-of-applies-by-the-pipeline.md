---
id: "2026-12-03-activate-the-approval-of-applies-by-the-pipeline"
scope: infrastructure
title: "Activate the approval of applies by the pipeline: what the founder applies, sets and accepts"
type: work-item
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-12-03"
closed: null
origin: founder decision 60 of 2026-12-03; ADR-0021
labels: []
satisfies: none
satisfies-reason: "An activation of a decision, with no requirement of its own: R17 is amended by ADR-0021."
value: 8
time-criticality: 5
risk-reduction: 8
size: 5
---

# Activate the approval of applies by the pipeline

## Description

ADR-0021 and its code are merged but off (`[approval] enabled = false` in `infrastructure/doors.toml`). In this order, each step by the founder (the platform's agent writes none of them):

1. Accept ADR-0021 (status proposed) and the amended R17.
2. Apply the bootstrap by hand (ADR-0009): it creates the Environment `apply-auto`, its variables, and the federation of the identity that applies for `apply-auto@refs/heads/main`. Read the plan first: it adds resources and destroys none.
3. On the second cloud platform, add the Environment `apply-auto` to the trust of the role that changes the mail account (configured by hand, as the role is). Record it in `configured-by-hand.yaml`.
4. Decide how a change to the control paths of the rules of the main branch gets the founder's review (`code_owner_review_repositories` in `infrastructure/source-control/rules.tf` is empty today; the record that returned code-owner review was closed on 2026-12-12 as not planned now); without a review rule an author could merge a change to the gate.
5. Finish the versioned, recoverable state of the applies: the drill of `state-restore-has-never-been-drilled`, which took over `2026-12-03-approve-applies-by-the-pipeline-3-versioned-recoverable-state` (closed as a duplicate on 2026-12-12).
6. Check on a real pull request of this monorepo that the review that stands for the verdict (`[verdict]` of `infrastructure/doors.toml`, the agent port of PR #178) writes its verdict as the check the file names, and install what it needs (a person's sign-in, GAP-010). The records of the App per role and of the judge check were closed on 2026-12-12: the agent port replaces them.
7. Turn on `[approval] enabled = true` in `doors.toml`, in a pull request the maintainer approves (the file is a control file). Off: every apply goes to the maintainer.

Read what the first automatic apply did, back from the platform, before the second (skill `approving-a-destroy`, rule 2).

## Log

- 2026-12-03, platform / phase-3-work-records (opus): created with the code of ADR-0021.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. Steps 4, 5 and 6 named records closed on 2026-12-12 and a product repository that no longer exists.
