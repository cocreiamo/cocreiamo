---
id: "2026-11-29-a-rerun-hid-a-race"
date: "2026-11-29"
observed_by: copilot
observed: "A test that passed on rerun was a write-then-exec race: it failed 106 of 300 rounds, and 0 of 300 after every executable was written to a staging name, closed and renamed before any thread forked."
evidence:
  - "A reproduction of 300 rounds before and after the change, in a product repository on 2026-11-29."
proposed_home: "skill: running-tests"
status: "promoted to skills/running-tests/SKILL.md at #20"
---
