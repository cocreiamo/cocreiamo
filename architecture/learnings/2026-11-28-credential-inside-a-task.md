---
id: "2026-11-28-credential-inside-a-task"
date: "2026-11-28"
observed_by: platform
observed: "A tool that needs a credential runs inside a repository task that loads it without printing it, not as an ad hoc command with the token inline; the second form was refused by a safety classifier."
evidence:
  - "cocreiamo/infrastructure session of 2026-11-28: command with an inline token refused by the classifier."
proposed_home: "charter: platform"
status: "captured"
---
