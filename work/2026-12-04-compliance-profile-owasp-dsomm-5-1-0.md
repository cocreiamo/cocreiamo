---
id: "2026-12-04-compliance-profile-owasp-dsomm-5-1-0"
scope: architecture
title: "Compliance profile of OWASP DSOMM 5.1.0"
type: work-item
state: dropped
closed: "2026-12-12"
owner: founder
author: author / architecture-profile-dsomm (sonnet) from cocreiamo
priority: normal
created: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "architecture/compliance/README.md"
  - "architecture/decisions/2026-12-04-owasp-dsomm-is-a-compliance-profile-run-in-parallel.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "shared/requirements/traceability.sysml"
  - "architecture/model/structure.sysml"
value: 5
time-criticality: 2
risk-reduction: 8
size: 13
---

# Compliance profile of OWASP DSOMM 5.1.0

## Description

The security profile of the organization: the DevSecOps Maturity Model of OWASP read as SysML requirements, owned by the founder with the copilot, as in [`compliance/README.md`](../architecture/compliance/README.md). It runs in parallel with the profiles of the standards, on the founder's instruction of 2026-12-04 ([decision](../architecture/decisions/2026-12-04-owasp-dsomm-is-a-compliance-profile-run-in-parallel.md)).

The profile is the directory [`model/compliance/owasp-dsomm-5-1-0/`](../architecture/model/compliance/owasp-dsomm-5-1-0/): one file per activity of levels 1 and 2 of every dimension, 102 files, each with its source (`OWASP DSOMM 5.1.0` and the dimension, sub-dimension, level and id of the activity), its applicability with the reason, and a verification, which is the founder's validation until a system requirement of a repository derives from it. Where a requirement of a repository already meets an activity the file names it in its header; where it does not, the header names the work item. The matrix is generated: `mise run model:matrix` in `architecture/`.

## Edition and licence, read at the source on 2026-12-04

- Edition: the data of the model, release `v5.1.0` of `devsecopsmaturitymodel/DevSecOps-MaturityModel-data` (commit `a2c1b7e6c7cc22de0d478027d76fd8d02c41fd7a`, published 2026-09-21). The standard string of every requirement is `OWASP DSOMM 5.1.0`.
- Licence: the `LICENSE` file of that repository, and of the application repository of the model, is the GNU General Public License version 3 (read from the repository and the GitHub licence record; the README only refers to the file). The text of the activities is therefore GPL-3.0 text.
- What follows: the licence of the text is not the licence of this repository's files, so no description, risk, measure or assessment of an activity is copied or quoted. An activity is identified by its dimension, sub-dimension, level and its id (uuid), which are identifiers and not text; its title is not written either, as for the clauses of a standard. Each requirement is a statement in the organization's words.
- Method: the data was read as released, the activities of levels 1 and 2 were listed with their ids and measures, and each requirement was written from what the activity asks, not from its sentences.
- One activity of the data has no level (the sub-dimension of static depth for applications, id `a8d7d1f1`): it is outside the profile until the model gives it one.

## Counts of levels 1 and 2

102 activities: 29 of level 1 and 73 of level 2. Applies 91, not applicable 11. Of those that apply, 34 are met by requirements that exist, and 57 have a gap, each with an open work item: 31 point only to work items that were open before this profile, 26 to a work item opened with it. The work items:

- [`2026-12-04-collect-logs-and-metrics-of-the-workers`](2026-12-04-collect-logs-and-metrics-of-the-workers.md): 2 activities
- [`2026-12-04-decide-on-a-second-reviewer-whose-approval-counts`](2026-12-04-decide-on-a-second-reviewer-whose-approval-counts.md): 1 activities
- [`2026-12-04-decide-the-people-practices-of-dsomm-for-one-person`](2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md): 6 activities
- [`2026-12-04-evaluate-a-component-before-adopting-it`](2026-12-04-evaluate-a-component-before-adopting-it.md): 2 activities
- [`2026-12-04-harden-and-probe-the-workers-and-the-sites`](2026-12-04-harden-and-probe-the-workers-and-the-sites.md): 4 activities
- [`2026-12-04-inventories-and-a-decommissioning-process`](2026-12-04-inventories-and-a-decommissioning-process.md): 6 activities
- [`2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites`](2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md): 4 activities
- [`2026-12-04-protect-the-main-branch-of-the-public-monorepo`](2026-12-04-protect-the-main-branch-of-the-public-monorepo.md): 1 activities
- [`2026-12-04-releases-carry-provenance-an-sbom-and-a-signature`](2026-12-04-releases-carry-provenance-an-sbom-and-a-signature.md): 1 activities
- [`2026-12-04-require-and-check-multi-factor-sign-in`](2026-12-04-require-and-check-multi-factor-sign-in.md): 4 activities
- [`2026-12-04-scan-the-cloud-and-environment-configuration`](2026-12-04-scan-the-cloud-and-environment-configuration.md): 4 activities
- [`2026-12-04-security-metrics-and-central-audit-logs`](2026-12-04-security-metrics-and-central-audit-logs.md): 7 activities
- [`2026-12-04-triage-scanner-findings-with-suppressions-and-exploit-likelihood`](2026-12-04-triage-scanner-findings-with-suppressions-and-exploit-likelihood.md): 4 activities
- [`2026-12-04-write-a-recovery-plan-for-the-critical-components`](2026-12-04-write-a-recovery-plan-for-the-critical-components.md): 1 activities
- [`2026-12-04-write-security-rules-and-a-register-for-ai-agents`](2026-12-04-write-security-rules-and-a-register-for-ai-agents.md): 7 activities
- [`2026-12-04-write-the-security-case-and-the-test-policy`](2026-12-04-write-the-security-case-and-the-test-policy.md): 5 activities

## Levels 3 to 5, one line per sub-dimension

No file yet: these start when the founder has read the matrix of levels 1 and 2.

- Agentic AI / Data Protection: 5 activities (level 3: 1, level 4: 3, level 5: 1); not yet assessed.
- Agentic AI / Guidance: 8 activities (level 3: 5, level 4: 2, level 5: 1); not yet assessed.
- Agentic AI / Isolation: 5 activities (level 3: 3, level 4: 2); not yet assessed.
- Agentic AI / Verification: 5 activities (level 3: 3, level 4: 1, level 5: 1); not yet assessed.
- Build and Deployment / Build: 2 activities (level 3: 1, level 5: 1); not yet assessed.
- Build and Deployment / Deployment: 8 activities (level 3: 4, level 4: 3, level 5: 1); not yet assessed.
- Build and Deployment / Patch Management: 1 activities (level 3: 1); not yet assessed.
- Culture and Organization / Design: 5 activities (level 3: 3, level 4: 1, level 5: 1); not yet assessed.
- Culture and Organization / Education and Guidance: 10 activities (level 3: 5, level 4: 4, level 5: 1); not yet assessed.
- Culture and Organization / Process: 2 activities (level 3: 2); not yet assessed.
- Implementation / Application Hardening: 4 activities (level 3: 2, level 4: 1, level 5: 1); not yet assessed.
- Implementation / Development and Source Control: 6 activities (level 3: 4, level 4: 1, level 5: 1); not yet assessed.
- Implementation / Identity and Access Management: 10 activities (level 3: 4, level 4: 4, level 5: 2); not yet assessed.
- Implementation / Infrastructure Hardening: 12 activities (level 3: 7, level 4: 4, level 5: 1); not yet assessed.
- Information Gathering / Logging: 5 activities (level 3: 3, level 5: 2); not yet assessed.
- Information Gathering / Monitoring: 10 activities (level 3: 5, level 4: 4, level 5: 1); not yet assessed.
- Information Gathering / Test KPI: 4 activities (level 3: 3, level 4: 1); not yet assessed.
- Test and Verification / Application tests: 3 activities (level 3: 1, level 4: 1, level 5: 1); not yet assessed.
- Test and Verification / Consolidation: 10 activities (level 3: 7, level 4: 2, level 5: 1); not yet assessed.
- Test and Verification / Dynamic depth for applications: 6 activities (level 3: 3, level 4: 1, level 5: 2); not yet assessed.
- Test and Verification / Dynamic depth for infrastructure: 4 activities (level 3: 2, level 4: 1, level 5: 1); not yet assessed.
- Test and Verification / Static depth for applications: 11 activities (level 3: 7, level 4: 2, level 5: 2); not yet assessed.
- Test and Verification / Static depth for infrastructure: 5 activities (level 3: 2, level 4: 3); not yet assessed.
- Test and Verification / Test Intensity: 3 activities (level 3: 2, level 4: 1); not yet assessed.

## Checklist

- [x] Licence and edition read at the source and recorded above.
- [x] One requirement file for every activity of levels 1 and 2, with applicability and verification.
- [x] Every gap has an open work item.
- [x] The README of the compliance method says that this profile runs in parallel, and lists it in its table.
- [ ] The founder has read the matrix and confirmed the applicability of each activity; the state stays open until then.
- [ ] Levels 3 to 5 are written after that confirmation.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
