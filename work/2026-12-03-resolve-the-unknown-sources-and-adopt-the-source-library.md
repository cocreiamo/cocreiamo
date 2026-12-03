---
id: "2026-12-03-resolve-the-unknown-sources-and-adopt-the-source-library"
scope: infrastructure
title: "Requirements: resolve the unknown sources and adopt the shared source library"
type: change-request
state: done
owner: platform
author: platform / macro-wave-2026-12-03 (opus)
created: "2026-12-03"
closed: "2026-12-03"
origin: ISO/IEC/IEEE 12207 gap of 2026-12-03 (requirements with no source) and inventory IN-27
labels: []
---

# Requirements: resolve the unknown sources and adopt the shared source library

Every requirement of `model/infrastructure.sysml` now names its source on a `// Source:` line: an ADR of this repository or a decision of the architecture repository. Two things remain.

## Requirements with no source found (`// Source: unknown`)

R5 (every gap registered), R6 (generated files current), R36 (deadlines watched), R37 (credentials rotate), R38 (watched domains match owned domains), R42 (token permissions given by the pipeline), R43 (a site token reaches its bucket alone), R45 (the map of the platform complete) and R47 (one list of the sites). Each was written with the work that built it and no ADR or decision asks for it. For each the founder either points at the decision that asked for it, or accepts it and a decision is recorded. Until then the shared check warns and does not fail (a source `unknown`).

Also: R22, R23 and R24 cite ADR 0009 (the things created by hand and adopted), and R32 cites the four ADRs that name their runbook; both are readings and not statements of those ADRs, so confirm them.

## Adopting the shared form

The shared library `Traceability` (`@Source`, kinds clause, stakeholder, decision) arrives with the next bump of `shared/`; it has no kind for an ADR. When the model moves to the shared form (one file per requirement), the `// Source:` lines become `@Source` lines, and an ADR is written as the decision record that stands behind it or a kind `adr` is added to the library. Ask `.github` for the kind.

## ADRs left in status proposed

Twelve ADRs are `proposed` although their decisions are applied: 0002 to 0011, 0013 and 0015. Whether that is intended is the founder's to say (inventory IN-24); the macro pull request changes none.

## Log

- 2026-12-03, platform / macro-wave-2026-12-03 (opus): created with the macro pull request.
- 2026-12-03, platform / session: the founder answered «si per tutti»: ADRs 0002 to 0011, 0013 and 0015 are accepted, and the nine requirements with no source are confirmed (ADR 0020 is their source). Still open: the readings of R22, R23, R24 and R32, and the move to the shared form.
- 2026-12-03, platform / drift-issues-reqs (sonnet): closed. `shared/` is at the commit that adds the source kind `adr`; the model is one file per requirement in `requirements/`, each with `@Source` (kind `adr` for an ADR of this repository, `decision` and `stakeholder` for the architecture repository), and `mise run requirements:trace` is in `check`. The nine confirmed requirements cite ADR 0020. The readings of R22, R23, R24 and R32 stay as written in the ADRs they cite; the founder's «si per tutti» of 2026-12-03 covered the unknown sources, and a wrong reading is a change of one `@Source` line.
- The requirement `theBranchOfAMergedPullRequestIsDeleted` cites ADR 0019, which states the deletion of a merged branch among the merge settings; no decision of the architecture repository names it.
