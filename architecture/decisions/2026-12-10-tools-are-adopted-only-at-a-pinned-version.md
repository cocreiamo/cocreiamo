---
id: "2026-12-10-tools-are-adopted-only-at-a-pinned-version"
date: "2026-12-10"
decided: "A tool is adopted only at a pinned version, and the rule is a fitness function: mise tools at an exact version with a checksum in mise.lock; actions by full commit; npm packages at an exact version with the lock file; container images by digest; OpenTofu providers and tflint rulesets at an exact version with the lock; a tool that a task downloads by itself (npx or uvx without a version, a download piped to a shell or saved as a file) is refused."
words: "«non adottare strumenti a versioni non fissate. è fitness function»"
supersedes: none
authorises: []
scope: ""
class: ""
end: ""
alternatives:
  - "Ranges with a lock file only: not chosen, the founder asked for versions that are fixed."
applied_in:
  - "shared/tools/src/lib/practice.ts"
  - "shared/standards/pinning-gaps.toml"
  - "AGENTS.md"
recorded_by: copilot
---

## Context

The founder gave the rule in the words above. The actions are also read by zizmor's unpinned-uses in the workflow check; the new check reads them again with the rest, so one place states the rule.

## Decision

1. The check `everyToolIsAdoptedAtAPinnedVersion` (shared/tools, run with the tests of the tree) enforces each kind.
2. Two gaps exist the day the rule is written and are listed in `shared/standards/pinning-gaps.toml`, which only shrinks: dependencies of package.json files still written as a range (resolved by the lock file), and tools of a task's own `tools` table that mise.lock does not hold yet. Closing them means writing the exact versions and regenerating the locks with their tools.
