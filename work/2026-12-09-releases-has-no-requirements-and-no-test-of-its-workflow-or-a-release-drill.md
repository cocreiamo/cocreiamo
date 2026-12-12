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
touches: ["releases/**", ".github/workflows/publish.yml"]
value: 3
time-criticality: 1
risk-reduction: 5
size: 8
---

# The release folder has no requirements, and its workflow and rollback are untested

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`releases/` has a script with nine good tests (`tests/test_copy.py`: digest read back, tag never moved, routes) but no model of requirements, no test of `publish.yml` (its permissions, its guard variable, the signature and attestation steps that follow the copy, which have never run) and no written way to withdraw a wrong release (a tag is never moved, so a rollback is a new tag; nobody has written that or tried it). The folder is where an image reaches users.

Acceptance:

1. A small model in `releases/model/` states: only a digest is copied, a tag is never moved, only declared routes are allowed, every release carries a signature, provenance and a bill of materials, and a wrong release is withdrawn by a new tag and a note; each with its verification.
2. A test over `publish.yml`: permissions are minimal per job, the attest job runs only after the copy and only when the copy succeeded, and the guard variable is the first condition.
3. A drill, once the guard is lifted by the founder for it, copies a harmless test image into a test route, verifies the signature and the attestation with the verification commands, and withdraws it; recorded in the Log.

Verified by: the requirement traceability check; the test; the recorded drill.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `releases-carry-provenance-an-sbom-and-a-signature`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
