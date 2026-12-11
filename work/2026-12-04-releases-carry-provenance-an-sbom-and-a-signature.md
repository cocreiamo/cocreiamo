---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: releases
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["releases/**", ".github/workflows/publish.yml"]
value: 5
time-criticality: 2
risk-reduction: 8
size: 5
---

# Releases carry provenance, an SBOM and a signature

## Description

No tag, no release and no attestation exist yet; `publish.yml` is disabled. When it is rebound: build once, attest the build provenance, produce an SBOM, sign keylessly, attach them to the release that release-please makes, and verify the digest at deploy. Closes Scorecard SBOM, Signed-Releases and Packaging, SLSA Build L1 to L3, the Best Practices signed releases; serves `released-artefacts-carry-provenance-and-bill-of-materials`. Anima's releases stay with the founder.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T13:00Z copilot / parent-session (opus): signature, SBOM and provenance added to the image path of publish.yml (still disabled) and to the deploy workflows of the three Workers through .github/actions/attest-worker; the sites workflow and the verification at deploy remain (work item attest-the-published-sites-and-verify-attestations-at-deploy). Left open: nothing has run yet
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Checked on 2026-12-09: the signature, SBOM and provenance steps are written in `publish.yml` (after the copy) and in `attest-worker` for the Workers, but `publish.yml` is guarded off and nothing has ever been released, so the claim is unverified end to end. See `releases-has-no-requirements-and-no-test-of-its-workflow-or-a-release-drill`.
