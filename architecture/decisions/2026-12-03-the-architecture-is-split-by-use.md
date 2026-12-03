---
id: "2026-12-03-the-architecture-is-split-by-use"
date: "2026-12-03"
decided: "The architecture is split by use: a file stays in cocreiamo/.github only if an agent working in another repository must read it; what is read to decide and to remember is in the public repository cocreiamo/architecture. The rule for public repositories changes from no plan details to no secrets, no real tenant names and no personal names. The stub of a hosted CI runner profile and the founder's desk are removed as useless: the roadmap is work items in git, and a site would only be a generated view."
words: "(relayed by the coordinator, not verbatim) Split by use: in .github only what an agent elsewhere must read; the architecture repository is public; the rule for public repositories is no secrets, no real tenant names, no personal names, not no plan details; remove the runner profile and the desk, which are useless."
supersedes: none
applied_in:
  - "this record"
recorded_by: copilot
---

Relayed by the coordinator. It refines `2026-12-03-the-github-repository-is-the-architecture-repository`, which put the whole architecture in .github: the part read on demand now lives here, the part every repository loads stays there.
