---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "the requirement it serves, releasedArtefactsCarryProvenanceAndBillOfMaterials, is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-adopt-the-security-workflows-of-the-gap-report.md",
    "work/2026-12-04-releases-carry-provenance-an-sbom-and-a-signature.md",
  ]
touches: [".github/workflows/site.yml", ".github/actions/attest-worker/**"]
value: 5
time-criticality: 3
risk-reduction: 8
size: 5
---

# Attest the published sites and verify the attestations at deploy

## Description

The deploy workflows of the three Workers attest the bundle they deploy (provenance and bill of materials, `.github/actions/attest-worker`), and `publish.yml` signs and attests an image once re-enabled. Two things remain. The reusable `site.yml` publishes a site artefact for callers in other repositories: attesting it needs `id-token: write` and `attestations: write` granted by every caller, a change to each of them, so it is decided with the callers. And nothing yet verifies at deploy: the deploy job should run `gh attestation verify` on the bundle it deploys (and `cosign verify` on an image before it is used), and fail on a missing or foreign attestation. Note that the bundle attested is a dry-run build of the same sources; `wrangler deploy` builds again, so the two bundles are expected to be equal and this is to be checked on the first run.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus) while adopting the release-integrity workflows (decision 2026-12-04-adopt-the-security-workflows-of-the-gap-report)
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (major): Finding: the attestation of a Worker (`.github/actions/attest-worker`) is made on a bundle built by `wrangler deploy --dry-run` in a job of its own, and the deploy job then runs `npm ci` and `wrangler deploy` again, so the bytes that are attested are not shown to be the bytes that are deployed, and nothing runs `gh attestation verify`. Acceptance added: the deploy job downloads the bundle the attest job produced and deploys that file, or verifies the attestation of its own bundle against the signer identity before deploying; a test over each deploy workflow asserts it. The reusable `site.yml` now attests when its caller asks (the company site does); the sites of clients in the private monorepo are still to be checked there.
