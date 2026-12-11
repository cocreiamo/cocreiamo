---
id: "2026-12-10-the-default-licence-is-agpl-or-later"
date: "2026-12-10"
decided: "The default licence of the organization's repositories is AGPL-3.0-or-later, not AGPL-3.0-only. anima follows the default and is no longer a departure. releases/ stays Apache-2.0 as a declared departure, because its tools and actions are included by others in their own projects and need a permissive licence."
words: "«si ok … però or-later preferisco»"
supersedes: "2026-11-30-licence-agpl"
authorises: []
scope: ""
class: ""
end: ""
alternatives:
  - "Keep AGPL-3.0-only as the default: not chosen, the founder prefers the or-later form."
applied_in:
  - "REUSE.toml"
  - "www/REUSE.toml"
  - "anima/REUSE.toml"
  - "releases/REUSE.toml"
  - "shared/skills/licensing-repositories/SKILL.md"
  - "shared/tools/src/lib/licence-default.ts"
recorded_by: copilot
---

## Context

The licence check of the work record 2026-12-10 needed the default stated once. The founder answered the proposal with the words above.

## Decision

1. The default is AGPL-3.0-or-later; the check `licenses:check-default` and the REUSE declarations name it.
2. A folder that departs from it says so in its own REUSE.toml with a line `# Departs from AGPL-3.0-or-later: <reason>`. The only departure of a folder of this repository is `releases/` (Apache-2.0): tools and actions that others include in their own projects, so they need a permissive licence.
3. Files adopted from other projects keep their upstream licence (an `override` annotation); that is not a departure of the repository.
