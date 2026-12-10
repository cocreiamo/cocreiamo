---
id: "2026-11-28-one-way-doors-session-hook"
date: "2026-11-28"
observed_by: copilot
observed: "The check of the one-way doors over workflows and tasks does not stop an interactive agent session; a hook that refuses the listed commands unless a decision exists is specified and not built."
evidence:
  - "skills/crossing-a-one-way-door/SKILL.md rule 5."
proposed_home: "check: a session hook over the patterns of policy/one-way-doors.toml"
status: "promoted to requirements/shared.sysml at #64"
effectiveness_review: "By 2027-01-31: doors crossed in a session without a decision, 0 since the hook"
---
