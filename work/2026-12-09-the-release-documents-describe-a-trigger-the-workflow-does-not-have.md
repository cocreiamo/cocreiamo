---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: releases
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-releases-carry-provenance-an-sbom-and-a-signature.md"]
touches:
  - "releases/README.md"
  - "releases/AGENTS.md"
  - ".github/workflows/publish.yml"
value: 2
time-criticality: 1
risk-reduction: 2
size: 1
---

# The release folder's README and instructions describe a trigger and a trust model the workflow lacks

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Read on 2026-12-09: `releases/README.md` says the workflow "starts only by a request made with a credential that the requesting repository keeps in an environment only its default branch enters", "cannot be started by hand or by a push", is started by a `repository_dispatch` of type `copy`, and that "this repository has one branch ... a change arrives as a pull request from a fork". `publish.yml` has only `workflow_dispatch` as trigger (startable by hand by anyone with write access), is disabled by the variable `RELEASE_ENABLED`, and the header says the monorepo's rebinding to the provenance of the image and the founder's approval is a later round. `releases/AGENTS.md` is titled "publish: instructions" and says "this repository has one branch" and that the rules are requested "with a work item (`infrastructure/`)". These sentences are the folder's trust model and they are false as written.

Acceptance: README and AGENTS say what is true today (disabled, started by hand, the guard variable, who may run it) and what is planned, in separate paragraphs; the title is the folder's name; a test over the README fails when it names a trigger the workflow does not declare.

Verified by: the test and its companion.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `releases-carry-provenance-an-sbom-and-a-signature`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
