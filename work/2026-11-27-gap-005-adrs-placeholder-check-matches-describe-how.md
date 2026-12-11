---
id: "2026-11-27-gap-005-adrs-placeholder-check-matches-describe-how"
scope: infrastructure
title: "GAP-005: The placeholder check of adrs matches the words describe how"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-27"
closed: null
origin: gaps.toml GAP-005, moved to a work record on 2026-12-03
labels: [gap]
value: 1
time-criticality: 1
risk-reduction: 1
size: 2
---

# GAP-005: The placeholder check of adrs matches the words describe how

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-005.

## Description

The check for placeholder text (ADR014) reports the section Decision Outcome as empty when its text contains the words "describe how", which also open a placeholder of the MADR template.

## Evidence

- Component: adrs.
- Version: 0.13.0.
- Impact: A complete decision record fails the check, and the message does not say which words caused it.
- Workaround: Reword the sentence. Found by removing one paragraph at a time.
- Upstream: not reported
- Closed when: The check matches the template's placeholders exactly, or names the text it matched.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-005; the entry is deleted.
