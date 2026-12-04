---
id: "2026-11-29-judges-notes-that-did-not-reopen-a-lot"
scope: shared
title: "Judges' notes that did not reopen a lot"
type: discussion
state: done
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: "2026-12-04"
origin: GitHub issue cocreiamo/.github#23
labels: []
---

# Judges' notes that did not reopen a lot

## Issue body (2026-11-29, founder)

The one list of the judges' notes left open when a lot entered this repository (a note does not reopen a lot; the next lot on the same files takes it).

From pull request 20 (guards, lead time, sourcing of rules):

- Three new skills are reached only through chains of pointers (`protecting-heavy-runs`, `limiting-judge-passes`, `handling-judge-notes`), and `licensing-repositories` only through its paths: check each is loaded before the work it governs.
- `skills/running-a-lot.md`: 'one push, one heavy run' and 'the suite is green' (rule 7) are not qualified for a base that has a merge queue.
- `skills/designing.md`: rule 4 (get the decision) and rule 14 with the core line (act on a reversible option) read as conflicting; say which wins when.
- The one-way doors' method spellings: see issue 22.

## Comments

### 2026-11-29, founder

From pull request 24 (the label exclusion accepts shell variables): the learning `2026-11-29-an-exclusion-was-tried-only-on-its-own-examples` is `captured` although its rule was written in the same change (it should read promoted at #24); rule 17 of `writing-fitness-functions` names the coordinator as its source although a learning observed it (the source is then the learning).

### 2026-11-30, founder

Notes of the judge on pull request 25 (head 214c820), left open by decision; none reopens the lot.

1. The source of `designing` rule 15 names "product repository pull request 81" without a repository or a learnings file a reader can find.
2. The source of the extension of `writing-standards` rule 14 is vague.
3. That extension sits after "Enforcer: the size check of R21" and reads as if the size check enforced it; it has no `Not:` and no enforcer of its own.
4. Two decision records (`2026-11-29-code-that-discards-durable-data-fails-closed`, `2026-11-29-bulk-approval-of-the-open-decisions`) now resolve to the pointer in `designing` rule 11, not to `designing-guards` rule 3.
5. `limiting-judge-passes` rule 2 still sends the reader to the first order of `designing` for the rule that moved.
6. The relation of `designing` rule 15 to its rule 2 and to the brief template is not stated.
7. The source of rule 15 states a chain of cause without marking its links read or assumed; its enforcer lacks "; not checked".
8. The questions of `designing-guards`, the judge-review template and the brief template cover only guards rules 1 and 2, not the new rule 3.

### 2026-11-30, founder

Notes of the judge on pull request 26 (head 46bc1bf), left open by decision.

1. Two homes for what waits on the founder: `reporting-to-the-leader` rule 5 (tasks of the backlog) and the founder's desk (issues labelled for the founder); one home per kind of fact is now unclear.
2. Two meanings of "done" side by side in `templates/writing-to-the-founder.md`: item 0 (on the default branch) and item 1 (on a branch with its commit).
3. Two rules claim the first line of a report (whether anything was changed; which tasks moved).
4. `reporting-to-the-leader` rule 4 partly repeats the template.
5. A task of the leader has no acceptance as verification names; template item "What I need from you" does not point to rule 5.
6. Order between the table of lots (`governing-parallel-work` rule 10) and "tasks moved" is not stated.
7. Whether a product session's coordinator loads the role file and so the new skill is unverified; the role has 3 bytes left.
8. "A first whole run usually finds defects" rests on one night; the rules assume a repository has a backlog and this repository has none.

## Log

- 2026-12-04T12:00Z done by copilot / branch-governance (sonnet) from cocreiamo: applied: rule 13 of running-a-lot qualifies "one push, one heavy run" and "green" for a base with a merge queue; rule 14 of designing says that reversibility decides between rules 4 and 14; protecting-heavy-runs is pointed to from running-a-lot. The notes about skills that no longer exist (limiting-judge-passes, handling-judge-notes, governing-parallel-work) and about the sources of rules rewritten since are obsolete; the learnings status note is a matter of the learnings register.
