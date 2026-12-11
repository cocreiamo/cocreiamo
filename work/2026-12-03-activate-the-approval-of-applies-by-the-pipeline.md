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

ADR-0021 and its code are merged but off. In this order, each step by the founder (the platform's agent writes none of them):

1. Accept ADR-0021 (status proposed) and the amended R17.
2. Apply the bootstrap by hand (ADR-0009): it creates the Environment `apply-auto`, its variables, and the federation of the identity that applies for `apply-auto@refs/heads/main`. Read the plan first: it adds resources and destroys none.
3. On the second cloud platform, add the Environment `apply-auto` to the trust of the role that changes the mail account (configured by hand, as the role is). Record it in `configured-by-hand.yaml`.
4. Return the founder's review on the control paths of the rules of the main branch (record `2026-12-03-return-code-owner-review-for-the-ai-author-pull-requests`); without it an author could merge a change to the gate.
5. Finish `2026-12-03-approve-applies-by-the-pipeline-3-versioned-recoverable-state`.
6. Check on a real pull request that the reviewer App writes `judge/verdict` on a pull request of this repository: it is installed on the product's repository alone today (record `2026-11-30-require-the-verdict-of-the-judge-on-the-products-main`), so install it here (a person's sign-in, GAP-010).
7. Turn on `[approval] enabled = true` in `doors.toml`, in a pull request the maintainer approves (the file is a control file). Off: every apply goes to the maintainer.

Read what the first automatic apply did, back from the platform, before the second (skill `approving-a-destroy`, rule 2).

## Log

- 2026-12-03, platform / phase-3-work-records (opus): created with the code of ADR-0021.
