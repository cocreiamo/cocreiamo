---
id: "2026-12-03-write-the-checks-of-the-reverse-extracted-requirements"
scope: infrastructure
title: "Checks still to write for the requirements extracted from what exists"
type: change-request
state: done
closed: "2026-12-04"
owner: platform
author: platform / macro-wave-2026-12-03 (opus)
created: "2026-12-03"
closed: null
origin: decision 59 of 2026-12-03 (reverse-extracted requirements), infrastructure macro pull request
labels: []
---

# Checks still to write for the requirements extracted from what exists

Requirements written by the macro pull request whose verification is not complete:

- `anAdoptedTextKeepsItsAuthorsLicence`: review-triggered; its verification is pending (`test_an_adopted_text_keeps_its_authors_licence`). The automatic check: every annotation of `REUSE.toml` that overrides the default licence names the authors of the adopted text in its copyright information, and its licence text is in `LICENSES/`.
- `actingCredentialsLiveWhereOnlyTheDefaultBranchEnters`: the verification is the run of `source-control/tests` on the Environment that promotes, with the run on the Environment of a site; extend the run to every Environment that holds a credential which acts (`updates`, the agents', the one that prepares a release), one assertion each.

Candidates not written because no source was found, or the source is a skill rule only, are listed in the pull request that opened this record; none is a new obligation here.

## Log

- 2026-12-03, platform / macro-wave-2026-12-03 (opus): created with the macro pull request.
- 2026-12-04T09:00Z copilot / parent-session (opus): the check of anAdoptedTextKeepsItsAuthorsLicence is written (infrastructure/tests/repository/test_adopted_texts.py: an annotation declared adapted names an author outside the organization, every licence text is present) and its pending entry removed; the Environment assertions remain
- 2026-12-04T09:20Z done by copilot / parent-session (opus): the run test_acting_credentials_live_where_only_the_default_branch_enters of source-control asserts every Environment that holds a credential which acts (updates, prepare-release, sync-forks, the agents') is entered only by a custom rule naming main; seen failing on a mutation of the rule of updates
