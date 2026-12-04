---
type: work-item
state: done
closed: "2026-12-04"
owner: platform
assignee:
author: platform / close-out (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [repositoryTextIsEnglish]
outcome: change
links: []
touches: []
---

# Check that repository text is English

## Description

`typos` checks spelling and does not tell a language. Design a check that fails a text file outside quotations (guillemets, `words` of a decision) in which words of another language than English outnumber a small threshold, for example a list of the most frequent Italian function words, and that a quoted word of the founder never trips.

Acceptance: a text file of this repository in Italian outside a quotation fails `mise run check`, and a test shows the check failing on one.

Requirement: `requirements/repository-text-is-english.sysml`, written on 2026-12-03 from the decision it names; verified by the review of each pull request until this check exists.

## Log

- 2026-12-03T00:00Z opened by platform / close-out (sonnet)
- 2026-12-04T08:05Z done by copilot / parent-session (opus): requirement noTrackedTextReadsAsItalianOutsideQuotations and its check, which reads the quotations and the pages of another language from _typos.toml; a single Italian sentence stays with the review under repositoryTextIsEnglish, still pending
