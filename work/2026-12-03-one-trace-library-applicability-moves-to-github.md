---
id: "2026-12-03-one-trace-library-applicability-moves-to-github"
scope: architecture
title: "One trace library: @Applicability and @Example move to .github"
type: work-item
state: done
owner: platform
author: author / epic-8 (sonnet)
priority: low
created: "2026-12-03"
closed: "2026-12-04"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "model/structure.sysml"
  - "shared/requirements/traceability.sysml"
---

# One trace library: @Applicability and @Example move to .github

## Description

The organization keeps one trace library, `requirements/traceability.sysml` of `cocreiamo/.github`. The architecture model needs two markers that it lacks, so for now they live in [`model/structure.sysml`](../architecture/model/structure.sysml): `@Applicability` (whether a clause applies, with the rationale) and `@Example`, with the enumeration `ApplicabilityKind`. The subject `Organization` stays local.

Move `@Applicability`, `ApplicabilityKind` and `@Example` into `requirements/traceability.sysml` of `.github`, then delete them from `model/structure.sysml` and adapt `mise-tasks/model/model_sources.py` to read them from the shared package.

Also change `trace_tool.run` of `shared/mise-tasks/requirements/trace_tool.py` to take the directory of the model as a parameter instead of hardcoding `requirements/`, so that this repository can call `requirements:trace` over `model/` instead of reusing its functions.

Done when `model/structure.sysml` holds only what is local, `mise run model:check` is green, and `requirements:trace` runs over `model/`.

## Log

- 2026-12-03, author / epic-8 (sonnet) from architecture: created while moving the model of pull request 8 onto the library of `.github`. The work-record format has the type `work-item`; this is the founder copilot's «task».
- 2026-12-04, author / close-the-12207-profile (sonnet): done, verified from the files: `@Applicability`, `ApplicabilityKind` and `@Example` are in `shared/requirements/traceability.sysml`; `architecture/model/structure.sysml` holds only the subject `Organization`; `model_sources.py` reads the markers of the shared library; `trace_tool` takes the directory of the model with `--model`, and `requirements:trace` runs over `model/` (task of `architecture/mise.toml`). `mise run //architecture:check` is the proof.
