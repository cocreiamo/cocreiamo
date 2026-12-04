---
id: "2026-11-29-one-way-doors-judge-the-method-on-the-parsed-words-of-the"
scope: shared
title: "One-way doors: judge the method on the parsed words of the command, not on the raw line"
type: problem-report
state: done
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: "2026-12-04"
origin: GitHub issue cocreiamo/.github#22
labels: []
---

# One-way doors: judge the method on the parsed words of the command, not on the raw line

## Issue body (2026-11-29, founder)

Found by the judge of pull request 20 (confirmation pass, head 96a9363), and older than that lot: the `delete` and `settings` doors recognise the HTTP method by a regular expression over the raw line. Each review found one more spelling the client accepts and the pattern misses; after the fixes of that lot these still pass unrecognised:

- `gh api -X "DELETE" repos/o/r` and `--method 'DELETE'` (quoted method)
- `gh api -X  DELETE repos/o/r` (two spaces)
- `gh api -iXDELETE repos/o/r` (short flags combined)
- the same forms with PATCH on the settings door

This is the class the standard now names in `skills/designing-guards.md`, rule 1: a guard written as a list of spellings is completed one spelling per review. To do, as its own lot: split the command into words as a shell would, read the method from the parsed flags (any spelling, any case, combined short flags, quoted values) and the endpoint from the positional argument — as `endpoint_of` already does for the label exclusion — and decide the door on those; a companion for every spelling above and for the ones already covered; state what is still not seen (a command continued over several lines, a method held in a variable).

Decided by the coordinator on 2026-11-29: pull request 20 enters without this, because the gap predates it and the lot narrows nothing it had; this issue is the next lot on that file.

## Log

- 2026-12-04T12:00Z done by copilot / branch-governance (sonnet) from cocreiamo: the delete and settings doors read the method of a gh api call from its parsed words (gh_api_calls in shared/tests/test_standards.py; fields methods and method_endpoint in standards/one-way-doors.toml), with a companion for each spelling of the record; still not seen: a call continued over several lines and a method held in a variable, as skills/one-way-doors says.
