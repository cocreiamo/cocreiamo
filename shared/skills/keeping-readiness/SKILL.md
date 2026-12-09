---
name: keeping-readiness
description: "Use when reading or changing the weekly readiness report, a checklist of a readiness framework, a severity level or the freeze, or when asked whether the organization is ready: the frameworks, what each covers, how each is checked, and when only stabilisation is done."
metadata:
  family: organization
  paths: "standards/readiness/**, readiness/**, mise-tasks/readiness/**, .github/workflows/readiness.yml"
---

# Keeping readiness

Readiness is a set of counts that may only fall, read every week from what exists, not a feeling. The frameworks below are the yardsticks; the report (`mise run readiness:report`) is the instrument; the freeze is the consequence. No server of ours is involved: the report runs in a scheduled workflow and ends as one work record.

## Use this when

- Reading the weekly report, or deciding whether new features may go on.
- Adding an item to a checklist of `standards/readiness/`, or answering one.
- A count grew, a scheduled run is red, or the founder asks how ready the platform is.

## Rules

1. **The report is counts only.** Per component: every list that may only shrink (`pending.toml`, `unframed.toml`, `inspections-pending.toml`, `flaky.toml`, `gaps.toml`, found by name in the tree), requirements no `satisfy` names, failed scheduled runs of the last seven days, work branches over their limit, dead links of the documents, the Scorecard, and the unmet items of each checklist. It names no secret, value or plan detail, because the repository is public. It is compared with the report committed last (`readiness/latest.json`): a count above it is a blocker. A framework that gained items is not charged for them. Source: decision `2026-12-09-stabilise-everything-around-the-products-before-new-features`, items 4 and 5.
2. **Three levels.** Blocker: the freeze holds. Major: a gap of the runs, branches or links, worked this week. Minor: a list to work down or a checklist to answer, worked in the order of the backlog. A count that grew is always a blocker.
3. **Blocker triggers**, each a function of the platform's own facts: (a) a scheduled run red for more than two days (the oldest run of the unbroken red streak is older than two days); (b) the last scheduled run of the backup failed, which is the restore drill; (c) the commit moment over its budget, the median critical path of `ci.yml` above the threshold of `criticalPathOfTheCommitMomentWithinBudget`; (d) a shrink-only count grew; (e) the secret scan finds anything. The first report holds some of them: the freeze begins as soon as it is merged. A trigger is added only with a decision of the founder and a test.
4. **The freeze: only stabilisation while a blocker is open.** No feature of a client site that was not asked for and no work on anima, as in the decision; everything else that makes the platform robust goes on. It lifts when the blockers are none, by the report and not by feeling. The exceptions the policy of the SRE workbook lists (a cause outside our service, users out of scope, errors counted wrongly) are named in the work record, never assumed.
5. **A checklist is data, one file per framework in `standards/readiness/`.** Each item has `id`, `level`, `title` in our words, and `verify`: `auto:<task>` (met when the task exists, its result is the check's own), `scorecard:<check>` (met at 10 or not applicable), or `manual` with `evidence`, a path that exists. An item with none of these, or whose path or task is missing, is a gap. A declared `exception` is a reason that counts the item apart; it is written, never silent.
6. **The Scorecard is a signal, not a target.** Read the detail of a check with a low score before acting; do not raise a score for its own sake. Its heuristics miss: the Code-Review check counts approvals of recent changes and does not read the merge queue, so a change judged in the queue can look unreviewed; the Signed-Releases check looks for signature files next to release assets, so an attestation of provenance can look unsigned; Maintained and Contributors cannot move by effort. Those are declared exceptions with the reason, and the item stays visible.
7. **Each framework covers one thing; none replaces another.** The map is the table below. The ISO/IEC 27001 file holds numbers and titles of Annex A only; the standard's text is copyrighted, and the library `../standard/` is private and never committed.

| Framework                                                   | Covers                                                                                                                                         | How we check it                                         |
| ----------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------- |
| Google SRE error budget policy                              | When to stop changing and work on reliability, and when to resume                                                                              | The report, the blockers and the freeze (rules 3 and 4) |
| Google SRE production readiness review and launch checklist | The operational side of a service before it is relied on: architecture, observability, incidents, capacity, failure, change, security, rollout | `sre-readiness.toml`, mostly manual with evidence       |
| OpenSSF Scorecard                                           | Automatic signal on the repository's practices                                                                                                 | The API, read-only; `scorecard.toml`                    |
| OpenSSF OSPS Baseline                                       | Security controls in three levels, by family (access, build, docs, governance, legal, quality, assessment, vulnerability management)           | `osps-baseline.toml`, partly automatic                  |
| OpenSSF Best Practices Badge                                | Criteria of passing, silver and gold for an open source project                                                                                | `best-practices-badge.toml`                             |
| SLSA Build track                                            | Integrity of what is built: provenance, hosted build, hardened build                                                                           | `slsa.toml`                                             |
| AWS Well-Architected Serverless Lens                        | Design of a workload with no server of ours: operate, secure, reliable, fast, cheap                                                            | `aws-serverless-lens.toml`                              |
| DORA                                                        | Five delivery metrics and the capabilities that move them                                                                                      | `dora.toml`; the metrics by `metrics:report`            |
| ISO/IEC 27001:2022 Annex A                                  | The 93 controls of an information security system, by number and title                                                                         | `iso-27001-annex-a.toml`, manual with evidence          |

## Questions to answer before proposing

- Which blocker trigger or count does this change touch, and does a test see it fail?
- Is an exception declared with its reason, or is the item simply left unanswered (which is a gap)?
- Does the report still contain counts only?

## Where the result goes

The checklists to `standards/readiness/`, the task to `mise-tasks/readiness/` and the root `mise.toml`, the weekly workflow to `.github/workflows/readiness.yml`, the committed counts to `readiness/`. The requirement is `readinessCountsMayOnlyFall`.

## Sources

- https://sre.google/workbook/error-budget-policy/: example policy: goals, no punishment, freeze of changes except top-priority issues and security fixes when the budget of four weeks is spent, exceptions, thresholds for a postmortem, escalation. Read 2026-12-09, SRE workbook version none.
- https://sre.google/sre-book/launch-checklist/: launch coordination checklist by architecture, capacity, failure modes, client behaviour, processes, development, dependencies, rollout. Read 2026-12-09, SRE book version none.
- https://sre.google/sre-book/evolving-sre-engagement-model/: the production readiness review: its aspects (architecture, instrumentation, emergency response, capacity, change, performance) and stages. Read 2026-12-09, SRE book version none.
- https://raw.githubusercontent.com/ossf/scorecard/main/docs/checks.md: each check, its risk and its limits; the page does not mention merge queues outside Branch-Protection nor attestations. Read 2026-12-09, Scorecard version v5.7.0 (as the API served it).
- https://api.securityscorecards.dev/projects/github.com/cocreiamo/cocreiamo: the result for this repository, read by the report. Read 2026-12-09, Scorecard version v5.7.0.
- https://baseline.openssf.org/: the Baseline is maintained by the Security Baseline SIG; current version; controls are MUST only. Read 2026-12-09, OSPS Baseline version 2026.08.28.
- https://baseline.openssf.org/versions/2026-08-28: the controls with their ids, levels and short titles (64 active, the last 14815 characters of the page not read). Read 2026-12-09, OSPS Baseline version 2026.08.28.
- https://www.bestpractices.dev/en/criteria/0: criteria of the passing level. Read 2026-12-09, Best Practices criteria version none.
- https://www.bestpractices.dev/en/criteria/1: criteria added at silver. Read 2026-12-09, Best Practices criteria version none.
- https://www.bestpractices.dev/en/criteria/2: criteria added at gold. Read 2026-12-09, Best Practices criteria version none.
- https://slsa.dev/spec/v1.0/levels: Build track levels L0 to L3 and provenance requirements; no Source track in v1.0. Read 2026-12-09, SLSA version 1.0.
- https://docs.aws.amazon.com/wellarchitected/latest/serverless-applications-lens/welcome.html: the lens, published 2022-07-14, and the pages of its pillars; its questions OPS 1-2, SEC 1-3, REL 1-2, PER 1 and COST 1 were read in the PDF of the lens, https://docs.aws.amazon.com/pdfs/wellarchitected/latest/serverless-applications-lens/wellarchitected-serverless-applications-lens.pdf. Read 2026-12-09, lens version of 2022-07-14.
- https://dora.dev/guides/dora-metrics/: five software delivery metrics (change lead time, deployment frequency, failed deployment recovery time, change fail rate, deployment rework rate); the page gives no numeric levels. Read 2026-12-09, DORA version none.
- https://dora.dev/capabilities/: the list of capabilities. Read 2026-12-09, DORA version none.
- https://www.iso.org/standard/27001: Annex A, numbers and titles of the 93 controls, read from the licensed copy in the private library because the page refused the read (HTTP 403); no text of a control is quoted or committed. Read 2026-12-09, ISO/IEC 27001 version 2022.
