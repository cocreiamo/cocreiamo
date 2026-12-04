---
id: "2026-11-29-spelling-scope-the-guillemet-exemption-to-decisions-as-rule"
scope: shared
title: "Spelling: scope the guillemet exemption to decisions, as rule 12 says"
type: problem-report
state: open
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: null
origin: GitHub issue cocreiamo/.github#19
labels: []
---

# Spelling: scope the guillemet exemption to decisions, as rule 12 says

## Issue body (2026-11-29, founder)

Found by the judge of pull request 17 (third pass, two notes, verdict success), decided by the coordinator as a follow-up.

Today `_typos.toml` ignores text between guillemets on one line in **every** file, while rule 12 of `skills/recording-decisions.md` says the spelling check lets through the `words` field and text between guillemets **in a decision**. An agent reading the rule would believe a quoted misspelling in a skill is still caught; it is not.

The narrower setting works (the judge tried it with the pinned version): a `[type.decision]` table with `extend-glob = ["20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*.md"]` and the guillemet pattern under it. A type's glob is matched on the file NAME alone, which is why the earlier trial with a path glob (`docs/decisions/*.md`) never applied. With the narrow setting the whole tree is clean.

To do: move the pattern under that type; say in the configuration's comment what it covers and why a path glob does not work; keep the companion (a quotation passes in a decision; a misspelt word outside it is caught) and add: a quoted misspelling in a skill is caught.
