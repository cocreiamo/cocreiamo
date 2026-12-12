---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
satisfies: none
satisfies-reason: "the requirements of the decision are listed in the description and in shared/tests/pending.toml; each step removes its own from the list"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-components-are-released-independently-from-their-own-green.md",
  ]
touches:
  [
    ".github/workflows/**",
    "release-please-config.json",
    ".release-please-manifest.json",
    "**/BUILD.bazel",
  ]
value: 13
time-criticality: 5
risk-reduction: 8
size: 13
---

# Release each component from its own green

## Description

The components and their graph are declared in Bazel (`shared/bazel/component.bzl`). The steps, each one pull request:

1. The promotion workflow: after a merge to `main`, run the tests of the affected components with their dependents and move `green/<folder>` for each that passed (`componentGreenAdvancesOnlyOnItsOwnPass`).
2. The release tool in manifest mode, one package per releasable folder, tags `<component>-vX.Y.Z`, run from the green refs; its pull request merged only by the founder (`componentsAreVersionedIndependently`, `releaseComesOnlyFromTheGreenOfItsComponent`, `releaseIsProposedOnlyForTouchedComponents`, `releasePullRequestIsMergedOnlyByTheFounder`).
3. Publication by digest with provenance, a bill of materials and the vulnerability scan (`releasedArtefactsAreReferencedByDigest`, `releasedArtefactsCarryProvenanceAndBillOfMaterials`, `artefactsAndDependenciesAreScannedForKnownVulnerabilities`).
4. The check that a title's scope names the touched components (`commitScopeNamesTheComponentsItTouches`).
5. Contract tests between components and the rollback runbook (`componentInterfacesHaveContractTests`, `rollbackRestoresThePreviousDigest`).

Done when a change to one component releases that component alone, from its green ref, by digest.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `releases-carry-provenance-an-sbom-and-a-signature`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
