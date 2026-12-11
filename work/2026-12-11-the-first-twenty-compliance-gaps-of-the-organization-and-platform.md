---
id: "2026-12-11-the-first-twenty-compliance-gaps-of-the-organization-and-platform"
scope: .
title: "The first twenty unmet controls of the organization and the platform, each with its evidence, its build or its proposed exception"
type: work-item
state: open
owner: platform
author: "platform / copilot (sonnet)"
priority: high
created: "2026-12-11"
satisfies: none
satisfies-reason: "a triage of the compliance engine's unmet controls; each row names the requirement that closes it"
outcome: change
links: []
---

# The first twenty unmet controls of the organization and the platform

## Description

The founder asked on 2026-12-11 («si per tutto FAI TUTTO … in macro pr») for the first batch of compliance gaps of the organization and the platform: the unmet controls that unblock the most frameworks, each with existing evidence linked, the missing evidence built, or an exception proposed. No client data.

The compliance engine (one control set, typed evidence, `compliance:check`) is not on main: it is the open pull request #161, stacked on #150, with the evidence of #163, the split of #165 and the gaps of #166 on top. An evidence link is a line of `shared/compliance/controls_*.cue`, which does not exist on main, so this record is the triage the links follow once #161 lands; writing them now would fork the engine's files.

How the twenty were chosen: the snapshot `shared/readiness/compliance.json` of #163 (after its links), applicable items with a pending part, grouped by control and ranked by the number of frameworks they hold back, then by items. Left out because an open pull request already closes them: provenance and bill of materials, code scanning (#164); private reporting, HTTPS and TLS on every zone, the provider register, alarms as records (#166); the administrators' sign-in (#165). The part of each control that belongs to a client site is the client's statement in the private monorepo and is not counted here.

Kinds: **link** (the evidence exists on main and only needs its line), **build** (a check, a document or a run to write), **private** (the evidence lives in the private monorepo: a check there, linked by digest), **exception** (proposed to the founder, never written without their words).

| # | Control | Frameworks held | What exists on main | Action |
| - | ------- | --------------- | ------------------- | ------ |
| 1 | required-checks-run-in-the-merge-queue-and-are-never-skipped | 4 | public part linked by #163 | private: the same check in the private monorepo |
| 2 | parsers-are-fuzzed-on-change-and-weekly | 4 | `fuzzing.yml` weekly, the Jazzer.js harness | link `fuzzing.yml` as periodic; build a registry check that fails on a parser without a fuzz target |
| 3 | main-branch-protected | 4 | the run of `infrastructure/source-control/tests/source-control.tftest.hcl` that asserts `non_fast_forward` and `deletion` (R49); `drift.yml` daily | link both: the test part to R49, the periodic part to `drift.yml` |
| 4 | every-released-component-has-a-dated-security-assessment-and-threat-model | 4 | nothing | build: a threat model per component of `services/` and `releases/`, dated, and a check that every component folder has one younger than a year |
| 5 | every-file-licensed | 4 | `licenses:check` (REUSE), requirement `every-file-licensed` | link `licenses:check`; build the licence scan of dependencies in `trivy.yml` with a denylist |
| 6 | code-linted | 4 | public part linked by #163 | private: the lint check of the private monorepo |
| 7 | artefacts-and-dependencies-are-scanned-for-known-vulnerabilities | 4 | `vulnerabilities:scan`, `osv-scanner.yml`, `trivy.yml` | link `trivy.yml` as periodic; build the end-of-life check of the runtimes |
| 8 | no-unmanaged-compute-or-network-resource-exists | 3 | the units of `infrastructure/`, the daily drift check | build: a fitness function that fails on a network or compute resource type no requirement names |
| 9 | links-in-documents-resolve | 3 | `links:check` (linked) and `links:check-external` | build: the scheduled run of `links:check-external`, linked as periodic |
| 10 | known-vulnerabilities-are-patched-within-the-fixed-times | 3 | the patch times of decision 2026-12-04, Renovate | build: a scheduled comparison of open findings with the patch times, which opens a work record when one is late |
| 11 | every-service-has-a-declared-slo-and-is-measured-against-it | 3 | the status monitor `services/status` | build: an SLO in each service's facts and a check that fails on a service without one |
| 12 | every-response-carries-security-headers | 3 | `services/sites` tests on the headers | build: a check after each deploy that reads the live headers of every site |
| 13 | every-public-hostname-passes-the-weekly-tls-scan | 3 | `infrastructure/doors.toml` | build: a weekly scan of every public name (testssl.sh, pinned by digest) that opens a work record on a failure |
| 14 | every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa | 3 | the open record `2026-12-09-write-the-dpa-template-and-the-article-30-record` | build: the Article 30 register of the organization with a test that each entry names its basis |
| 15 | every-dependency-pinned | 3 | public part linked by #163 | private: the same check in the private monorepo |
| 16 | each-night-the-last-backup-is-restored-into-a-throwaway-database | 3 | `backup.yml` nightly; the restore drill is in the open #153, weekly | exception proposed: a weekly restore drill instead of a nightly one for the organization's copies, since the recovery point and time decided on 2026-12-09 are 24 hours and the drill proves the restore, not the age of the copy (the nightly run already fails on a copy older than a day) |
| 17 | dependency-updates-are-proposed-automatically | 3 | the test of the requirement, the shared Renovate preset | build: extend the test so that every repository's configuration extends the shared preset; the monthly manual read becomes an exception proposed, the test replacing it |
| 18 | check-task-scans-history-for-committed-secrets | 3 | `secrets:check` (gitleaks), linked | exception proposed: the pending attestation asks for a malformed-input test of each service, which is another control (input validation); move it there rather than attest it here |
| 19 | a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks | 3 | the decision on the security address (2026-12-09) and the open record `2026-12-09-write-the-notification-procedures` | build: the runbook with the 24-hour, 72-hour and one-month steps, linked from `SECURITY.md`, a test that it exists and holds them, and a yearly tabletop drill as a work record |
| 20 | workflows-secure | 2 | public part linked by #163 | private for the private monorepo; build zizmor in CI to replace the pending attestation |

Count, a row may hold two kinds: link 4 (rows 2, 3, 5, 7); build 11 (rows 4, 8 to 14, 17, 19, 20) plus the builds beside rows 2, 5 and 7; private 4 (rows 1, 6, 15, 20); exception proposed 3 (rows 16, 18 and the manual part of 17). None is closed by this record alone.

Acceptance:

1. #161 is on main and every **link** above is a line of its control, with `compliance:check` green.
2. Each **build** row has its requirement, its test seen failing and its companion, and its control links it.
3. Each **exception** has the founder's words in a decision, or the row becomes a build.
4. Each **private** row has its record in the private monorepo.

## Log

- 2026-12-11T00:00Z opened by platform / copilot (sonnet), from the snapshot of #163
