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

The founder's decision of 2026-12-12: what is released carries provenance, a bill of materials (SBOM) and a signature, so this record stays for whatever is released (the monorepo's images and Workers).

No tag, no release and no attestation exist yet; `.github/workflows/publish.yml` is disabled (guard variable `RELEASE_ENABLED`, started only by `workflow_dispatch`). The signature, SBOM and provenance steps are written after the copy in `publish.yml` and in `.github/actions/attest-worker` for the Workers, but have never run end to end. When it is rebound: build once, attest the build provenance, produce an SBOM, sign keylessly, attach them to the release, and verify the digest at deploy. Closes Scorecard SBOM, Signed-Releases and Packaging, SLSA Build L1 to L3, the Best Practices signed releases; serves `released-artefacts-carry-provenance-and-bill-of-materials`.

Open points folded in from four records closed as duplicates on 2026-12-12:

1. Each component is released from its own green: the promotion workflow moves `green/<folder>` for each affected component that passed, and the release tool in manifest mode proposes tags `<component>-vX.Y.Z` only from the green refs and only for touched components; the release pull request is merged only by the founder; publication is by digest with provenance, SBOM and the vulnerability scan; contract tests between components and a rollback runbook (formerly `release-each-component-from-its-own-green`).
2. Only the pipeline creates the tags `<component>-v*` and the refs `green/*`: the rulesets `release-tags` and `green-refs` of `infrastructure/source-control/rules.tf` forbid deletion and force push; restricting creation needs the promoting App as the only bypass actor, which the platform hides from a reader (GAP-009), so it is set by the pipeline, listed in `infrastructure/configured-by-hand.yaml`, read back and the entry updated (formerly `restrict-who-creates-release-tags-and-green-refs`).
3. `releases/` states its requirements (only a digest is copied, a tag is never moved, only declared routes, every release carries a signature, provenance and an SBOM, a wrong release is withdrawn by a new tag and a note), `publish.yml` has a test (minimal permissions per job, the attest job runs only after a successful copy, the guard variable is the first condition), and one drill, once the founder lifts the guard for it, copies a harmless test image into a test route, verifies signature and attestation, withdraws it, and is recorded in the Log (formerly `releases-has-no-requirements-and-no-test-of-its-workflow-or-a-release-drill`).
4. `releases/README.md` and `releases/AGENTS.md` say what is true today (disabled, started by hand with `workflow_dispatch`, the guard variable, who may run it) and what is planned, in separate paragraphs, the title of AGENTS.md is the folder's name, and a test over the README fails when it names a trigger the workflow does not declare (formerly `the-release-documents-describe-a-trigger-the-workflow-does-not-have`).

Acceptance: a release of one component made from its green ref carries a verified signature, provenance and SBOM, and the verification at deploy fails on a digest without them; points 1 to 4 are met, each with a test seen failing and then passing.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T13:00Z copilot / parent-session (opus): signature, SBOM and provenance added to the image path of publish.yml (still disabled) and to the deploy workflows of the three Workers through .github/actions/attest-worker; the sites workflow and the verification at deploy remain (work item attest-the-published-sites-and-verify-attestations-at-deploy). Left open: nothing has run yet
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Checked on 2026-12-09: the signature, SBOM and provenance steps are written in `publish.yml` (after the copy) and in `attest-worker` for the Workers, but `publish.yml` is guarded off and nothing has ever been released, so the claim is unverified end to end. See `releases-has-no-requirements-and-no-test-of-its-workflow-or-a-release-drill`.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary; the open points of four duplicates folded in; the wording about the product's own releases removed (founder: «anima sarà rilasciato per questo serve Rilasci con provenienza, SBOM e firma», «per ora, non creiamo anima»). Records closed as duplicates: `release-each-component-from-its-own-green`, `restrict-who-creates-release-tags-and-green-refs`, `releases-has-no-requirements-and-no-test-of-its-workflow-or-a-release-drill`, `the-release-documents-describe-a-trigger-the-workflow-does-not-have`.
