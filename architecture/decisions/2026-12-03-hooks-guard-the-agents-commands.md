---
id: "2026-12-03-hooks-guard-the-agents-commands"
date: "2026-12-03"
decided: "The hooks guard the commands of the agents: a bare python is refused, polling of a platform is refused, a sleep loop is refused, a recursive removal of a temporary root is refused, and a script that carries a denied command is refused."
words: "ok tutte"
supersedes: none
applied_in:
  - "the requirements of cocreiamo/.github listed below"
recorded_by: copilot
---

The hooks refuse these commands before they run; a refusal is reported, never worked around.

The requirement files of `cocreiamo/.github` for which this record is the source (one file per requirement; each names this record as its decision):

- `hook-refuses-bare-python`
- `hook-refuses-platform-polling`
- `hook-refuses-sleep-loops`
- `hook-refuses-recursive-removal-of-temporary-root`
- `script-carrying-a-denied-command-is-refused`

The founder answered «ok tutte» to the list of the sources of the .github requirements whose source was not yet a record (decision 58 of 2026-12-03); this is one of the three new records of that list. Nothing is changed outside `cocreiamo/.github` by this record.
