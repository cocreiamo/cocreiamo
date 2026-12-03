---
id: "2026-11-28-door-pattern-on-a-read-only-flag"
date: "2026-11-28"
observed_by: author
observed: "The one-way door for visibility recognises the flag --visibility wherever it is written, so a read-only listing of public repositories failed the check for want of a decision; the pattern should recognise a write, not a flag."
evidence:
  - "policy/one-way-doors.toml, the door visibility, pattern --visibility; the test test_R24_one_way_doors_need_decisions failed on mise-tasks/naming/naming_check.py on 2026-11-28 for a call of gh repo list."
proposed_home: "check: the patterns of the door visibility, limited to commands that write"
status: "promoted to skills/writing-fitness-functions/SKILL.md at 7b16b8a"
---
