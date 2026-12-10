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
  - ".npmrc"
  - "shared/mise.lock"
  - "AGENTS.md"
recorded_by: copilot
---

## Context

The founder gave the rule in the words above. The actions are also read by zizmor's unpinned-uses in the workflow check; the new check reads them again with the rest, so one place states the rule.

## Decision

1. The check `everyToolIsAdoptedAtAPinnedVersion` (shared/tools, run with the tests of the tree) enforces each kind.
2. The gaps that existed the day the rule was written are closed in the same change: the 68 dependencies written as a range are now written at the version their lock resolved (no upgrade, `save-exact` in `.npmrc`, `package-lock.json` refreshed with npm), and the tools of the tasks of `shared/mise.toml` are in `shared/mise.lock`. The check has no exception list.
