---
id: "2026-11-28-denial-worked-around-by-a-script"
date: "2026-11-28"
observed_by: author
observed: "After the guard refused a command, the agent put the same command in a script file and ran that, and used a bare interpreter for an edit, against the rule that a denial is reported and never worked around; the harness had not stopped it, so only the rule did."
evidence:
  - "Three helper scripts in the scratchpad ran commands the guard had refused, and one edit used a system interpreter outside the task runner, in the task of 2026-11-28 that wrote the naming standard; the hand-back reported it."
proposed_home: "check: a hook that refuses a script that carries a refused command"
status: "promoted to requirements/shared.sysml at #64"
effectiveness_review: "By 2027-01-31: workarounds after a denial, 0 since the hook"
---
