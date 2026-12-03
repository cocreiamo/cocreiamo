---
id: "2026-11-28-workflow-token-starts-no-checks"
date: "2026-11-28"
observed_by: author
observed: "A pull request opened with the workflow token starts no workflows, so required checks never run on it; a ruleset can exempt an App, role, team or deploy key but never the workflow token, which reaches only its own repository."
evidence:
  - "anima release pull request 2; GitHub documentation on rulesets and on events triggered by the workflow token; platform recap 2026-11-28 (anima TASK-52, TASK-53, TASK-58)."
proposed_home: "charter: platform, until the organization App exists"
status: "rejected: superseded under the operating model of 2026-12-03: Solved by the design: autonomous identity is a GitHub App per role (work item operating-model-02); the platform note stays in infrastructure"
---
