---
id: "2026-11-29-a-log-prints-what-a-workflow-passes-to-an-action"
date: "2026-11-29"
observed_by: platform
observed: "A job log shows every input a workflow passes to an action, variables included; only secrets are masked."
evidence:
  - "the run of 2026-11-28 after pull request 56; docs/adr/0008-plan-visibility.md point 6"
proposed_home: "check: mise-tasks/pipeline/leak-check"
status: "promoted to infrastructure/docs/adr/0008-plan-visibility.md at 1034732"
---
