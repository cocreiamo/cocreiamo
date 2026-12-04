---
id: "2026-12-03-shape-at-scale-comparison"
scope: architecture
title: "Comparison of what exists against the five gates of the shape at scale"
type: work-item
state: done
closed: "2026-12-04"
owner: founder
author: coordinator
priority: low
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
  - "decisions/2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day.md"
  - "work/2026-12-03-gate-3-second-factor-research.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
---

# Comparison of what exists against the five gates of the shape at scale

## Description

Read-only comparison, made on 2026-12-03 against the section "Shape at scale" of [`strategy/operating-model.md`](../architecture/strategy/operating-model.md). Nothing compared was changed. Verdicts: consistent, to change, question. Pull requests were read with `gh pr view` and `gh pr diff` (cocreiamo/.github 63, 64, 65; cocreiamo/architecture 7, 8). Rulesets were read in `infrastructure/source-control/rules.tf` as code; the live state, and the one rule configured by hand, were not read.

## To change

- Rulesets (all repositories but one): the merge queue exists only for `anima` (`queue = true`; batch of 5, 60-minute response timeout). Every other repository merges directly when checks pass. Gate 1 asks the queue everywhere that takes volume; the 60-minute timeout contradicts the target of 10 to 15 minutes.
- Rulesets, required checks: none of them requires the requirements trace, a secret scan or a licence check by name. Present: `check`, a conventional-title check, dependency review (infrastructure, anima), `reuse` and system tests (anima). Signatures are required everywhere (`required_signatures`).
- Rulesets, gate 2: no ruleset requires a verdict check of the reviewer identity; `required_approving_review_count = 0` by design (ADR-0006: the only maintainer cannot approve their own pull request). Anima task 364 is the item that adds it.
- Rulesets, gate 3: `require_code_owner_review = false` everywhere, so the `CODEOWNERS` file of `.github` pull request 63 would only suggest a reviewer, not bind. And with the founder as both author (the copilot pushes under their identity) and owner, GitHub would not let the author approve their own pull request. Gate 3 needs a mechanism: see [`2026-12-03-gate-3-second-factor-research`](2026-12-03-gate-3-second-factor-research.md).
- Epic [`2026-12-03-epic-migration-to-the-operating-model`](2026-12-03-epic-migration-to-the-operating-model.md) (on architecture pull request 8's branch): its phases do not name the scale target or the five gates; the exit criteria say nothing about gate 1 checks on volume, the revert on a red main (gate 4) or the digest (gate 5). The epic changes only by a founder decision: a decision request is needed, not an edit. Children to add: this item and the gate 3 research.
- Architecture pull request 8: 22 stakeholder requirements, none for the scale target, the five gates or the one-way-door second factor. A stakeholder requirement for each, with this decision as the source, is to be added there or next to it.
- `.github` pull request 64, skill `preparing-a-decision-request`: the unit is one line per choice, yes or no; consistent with gate 5, but the skill should say that a request touching only a non-door path is not sent to the founder at all (principle 1).
- `.github` pull request 65, skills `using-github-merge-queue` and `using-github-apps`: add the scale rules (batching, checks under 10 to 15 minutes, flaky checks) and the gate 3 findings (an App cannot be shown to be a required reviewer; reviews by token).
- Gap 12 (delete GitHub issues) against anima task 361 (the founder decides through questions as issues, guarded by membership): the two conflict; see the questions.
- Gap 5 text ("platform: judge plus the founder's apply approval"; "releases: always the founder") is consistent in substance, but "always" is per change, where gate 3 says per path of a one-way door and a few a day. The text should name the paths.

## Question

- Is the second seat for a founder approval account accepted (option 1 of the gate 3 research)? Without it gate 3 is a convention against the copilot.
- Who is the reverter of gate 4 (an automatic revert on red main): a workflow with the author App, and is a revert of a one-way-door path itself a door?
- Anima task 361 (decisions through issues) against gap 12 (issues deleted): which survives, and do the founder's answers through GitHub pass the second factor in the interface?
- Notification approval links (gap 24): consistent only if the link opens GitHub's interface where the second factor is asked; a link that approves by itself would defeat gate 3.
- Does the fast lane (gap 15, `work/`-only pull requests) merge with no judge verdict? Gate 2 says always.
- `.github` pull request 63, `CODEOWNERS`: lists governance paths (`agents/`, `roles/`, `principles/`, `hooks/`, the generator, the file itself). Missing from gate 3's list: security controls, release, apply, licences, strategy (the last belongs to architecture, whose rule is the founder with the copilot). Which of those are paths in `.github`?
- Admin bypass: `rules.tf` declares no bypass actor for any ruleset and says nobody bypasses; whether the organization's owners can still bypass on the platform was not read live. To be confirmed.

## Consistent

- `.github` pull request 63 (two roles, three teams, driver is the copilot or the deterministic workflow): no coordinator agent; the reviewer is a separate role and identity (gate 2). `CODEOWNERS` over the agent configuration matches the self-modification door of gate 3.
- `.github` pull request 64: the incident, vulnerability and decision-request skills; the learnings applied as rules and checks (gate 5: learnings become rules, with an effectiveness review).
- `.github` pull request 65: one technology library; no gate affected.
- Architecture pull request 7: records only (status of learnings); consistent with gate 5.
- Architecture pull request 8: the stakeholder requirements `autonomy-by-risk-class`, `auto-merge-is-on` and `measured-promotion` are the ground of gates 1, 2 and 5; the trace check is a gate 1 required check once it runs in CI.
- Rulesets: signatures required, no force push or deletion (`non_fast_forward`, `deletion`), conversations resolved, a queue with `ALLGREEN` grouping for anima, no bypass actor declared, a single-branch rule for `publish`.
- Operating model sections on autonomy levels, injection (shield right: kill switch, judge rejecting out-of-scope `touches`) and metrics: gates 2, 4 and 5.

## Where anima's tasks 354 to 370 (the factory) fit

| Gate                 | Tasks                                                                                                                                                                |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1 Main green         | 364 (binding of the verdict check and auto-merge, a request to the platform), 365 (auto-merge after the verdict)                                                     |
| 2 Independent review | 358 (writer and judge workflows), 364, 366 (a second adapter, which lessens correlated errors), 367 (allowlist per role)                                             |
| 3 Risk class         | 355 (the privileged commit through the API, checked), 361 (founder questions; see the question above), 367                                                           |
| 4 After merge        | 370 (a label stops the agents: the kill switch and the human take-over), 357 (runner firewall), 356 (no GitHub token in the agent step)                              |
| 5 Supervision        | 362 (static view), 363 (cost per run), 368 (answers into decision records), 360 (scheduling and work in progress), 369 (roles that stay local), 359 (the pilot task) |
| 5 shield             | 354 (the first adapter of the agent port), 356, 357                                                                                                                  |

Not covered by any task: the automatic revert on a red main and the promotion before release (gate 4), the daily digest and the sample re-read (gate 5), the merge queue's timeout and batching for volume (gate 1). Candidates for new work items once the founder confirms.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: created from the comparison asked after the decision of the late afternoon.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): Read-only comparison already written; follow-ups are separate records
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the comparison is written in the record; its follow-ups are records of their own
