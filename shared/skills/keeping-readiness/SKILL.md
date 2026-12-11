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
5. **A checklist is data, one file per framework in `standards/readiness/`.** Each item has `id`, `level`, `title` in our words, and `verify`: `auto:<task>` (met when the task exists, its result is the check's own), `scorecard:<check>` (met at 10 or not applicable), or `manual` with `evidence`, a path that exists. An item with none of these, or whose path or task is missing, is a gap. A declared `exception` is a reason that counts the item apart; it is written, never silent. An item may carry `scf`, the list of Secure Controls Framework control ids whose official mapping names it; it is read from the SCF workbook, never guessed, and left out where the SCF has no mapping.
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
| EU Cyber Resilience Act                                     | Annex I essential requirements, manufacturer duties of Article 13, reporting of Article 14 (applies since 2026-09-11)                          | `cra.toml`, manual with evidence                        |
| CIS Controls v8.1, IG1                                      | The 56 safeguards of essential cyber hygiene                                                                                                   | `cis-controls-v8-ig1.toml`                              |
| GDPR                                                        | The organization's own duties as controller, never those of a client                                                                           | `gdpr.toml`                                             |
| WCAG 2.2 A and AA, European Accessibility Act               | Success criteria of the web content, and the duties of service providers                                                                       | `wcag-2.2-aa-eaa.toml`                                  |
| internet.nl and MDN HTTP Observatory                        | Each test of the website and mail tests and of the Observatory, for www, status and client sites                                               | `internet-nl-and-observatory.toml`                      |
| WordPress hardening guide                                   | The official hardening measures, for client sites only                                                                                         | `wordpress-hardening.toml`                              |
| OWASP ASVS 5.0.0                                            | 345 verification requirements of web applications in three levels                                                                              | `owasp-asvs.toml`                                       |
| NIST SSDF (SP 800-218 v1.1)                                 | The 42 tasks of secure software development                                                                                                    | `nist-ssdf.toml`                                        |
| FinOps Framework, FOCUS                                     | The 22 capabilities of cost practice; FOCUS as candidate common format of a cost port                                                          | `finops-framework.toml`                                 |
| NIS2 Directive                                              | The measures of Article 21, governance of Article 20 and reporting of Article 23                                                               | `nis2.toml`                                             |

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
- https://eur-lex.europa.eu/eli/reg/2024/2847/oj: Regulation (EU) 2024/2847 (Cyber Resilience Act), Annex I, Articles 13, 14 and 71; the text was read from the Publications Office copy, https://publications.europa.eu/resource/celex/32024R2847, because EUR-Lex refuses automated reads. Read 2026-12-09, version of 2024-11-20.
- https://publications.europa.eu/resource/celex/32022L2555: Directive (EU) 2022/2555 (NIS2), Articles 20, 21 and 23. Read 2026-12-09, version of 2022-12-27.
- https://publications.europa.eu/resource/celex/32016R0679: Regulation (EU) 2016/679 (GDPR), Articles 5 to 37 and 44; the titles of all articles were also read at https://gdpr-info.eu/. Read 2026-12-09, version of 2016-04-27.
- https://publications.europa.eu/resource/celex/32019L0882: Directive (EU) 2019/882 (European Accessibility Act), Articles 4, 13, 14 and Annex I sections III and IV. Read 2026-12-09, version of 2019-04-17.
- https://www.w3.org/TR/WCAG22/: the success criteria of levels A and AA; 4.1.1 is obsolete and removed. Read 2026-12-09, WCAG version 2.2 (Recommendation of 2024-12-12).
- https://www.cisecurity.org/controls/v8-1: with the guide of CIS Controls v8.1 (PDF, August 2024), the 56 safeguards marked IG1; the guide was read from a university mirror of the CIS PDF because the CIS page lists no safeguards. Read 2026-12-09, CIS Controls version 8.1.
- https://internet.nl/about/: with the source of its tests (https://raw.githubusercontent.com/internetstandards/Internet.nl/main/checks/categories.py), the categories and subtests of the website and mail tests; the pages of the tests are not readable by a tool. Read 2026-12-09, internet.nl version v1.12.1.
- https://developer.mozilla.org/en-US/observatory/docs/tests_and_scoring: with the folder of tests of the MDN HTTP Observatory source, twelve tests; the page's table did not load, so the test names come from the source folder. Read 2026-12-09, Observatory algorithm version 4.
- https://developer.wordpress.org/advanced-administration/security/hardening/: the hardening measures. Read 2026-12-09, WordPress documentation version none.
- https://raw.githubusercontent.com/OWASP/ASVS/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv: the 345 requirements and their levels; ASVS 5.0.0 (May 2025) is the current release. Read 2026-12-09, ASVS version 5.0.0.
- https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-218.pdf: the 42 tasks; version 1.2 (SP 800-218 Rev. 1) exists only as an initial public draft of 2025-12-17. Read 2026-12-09, SSDF version 1.1.
- https://www.finops.org/framework/: with https://www.finops.org/framework/capabilities/, four domains and 22 capabilities (the capability page loads by script, so the names come from the framework page). Read 2026-12-09, FinOps Framework version 2026 edition.
- https://focus.finops.org/focus-specification/: the specification, its five datasets and the providers that export it. Read 2026-12-09, FOCUS version 1.5.
- https://github.com/securecontrolsframework/securecontrolsframework/releases/tag/2026.4: the official SCF workbook, columns for CIS CSC v8.1 IG1, NIST 800-218, GDPR, NIS2 and the Cyber Resilience Act Annex I; the Article 13 and 14 columns of the workbook do not follow the final article numbers and were not used. Read 2026-12-09, SCF version 2026.4.
