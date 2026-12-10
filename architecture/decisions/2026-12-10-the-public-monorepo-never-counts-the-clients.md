---
id: "2026-12-10-the-public-monorepo-never-counts-the-clients"
date: "2026-12-10"
decided: "The public monorepo never says how many clients there are, nor anything else that tells who they are: a text says the client sites or a client site, without a number, and a quoted placeholder for them is generic too."
words: "«\"[the client sites]\" ma neanche parla generico senza numero»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Withhold the names and keep the count: not chosen; with few clients, a count narrows who they are, and it goes stale the day one is added."
applied_in:
  - "AGENTS.md"
  - "infrastructure/requirements/no-client-name-in-clear.sysml"
  - "infrastructure/tools/src/repository/secrets.ts"
  - "infrastructure/tools/tests/tree/real-names.test.ts"
  - "infrastructure/tools/tests/tree/secrets.test.ts"
recorded_by: copilot
---

## Context

The real names of the clients were already withheld from public text, but decision records, strategy and the registers of the infrastructure still said how many client sites there were, and quoted the founder with a counting placeholder.

## Decision

1. Public text names the clients only generically: "the client sites", "a client site", "the clients"; never a number, in words or digits, in English or Italian.
2. A quoted word of the founder that named the clients keeps a bracket placeholder, and the placeholder is generic: `[the client sites]`.
3. The guard of real names refuses a client count too: `clientCountsInText` scans every tracked text of the monorepo outside `third_party/` and `.claude/`.

## Consequences

The scan is a second net of spellings: a count it does not recognise (another language, a number far from the word) is the reviewer's. The codenames of the client cells are still listed in the tree, as files; their number is visible there and is not text this rule rewrites. Undo: remove the patterns and the test.
