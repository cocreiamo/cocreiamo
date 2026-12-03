---
id: "2026-12-03-the-pipeline-approves-applies-by-itself-when-nothing-is-destroyed"
date: "2026-12-03"
decided: "The pipeline approves an apply by itself when a check that reads the plan finds no destroy and no one-way door and the independent reviewer's verdict is positive; an apply that destroys something or touches a one-way door is approved by the founder with the passkey."
words: "si per tutto"
supersedes: none
applied_in:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
recorded_by: copilot
---

The target rule, to be built in phase 3 of the migration: (1) a check that reads the plan, counts the destroys and recognises the resources that are doors (Apps, organization permissions, secrets), and fails closed, so a plan it cannot classify goes to the founder; (2) the independent reviewer's verdict required for the apply; (3) versioned, recoverable state.

Until the three are merged the founder approves every apply (a transition with an exit criterion); the first automatic apply is the one after their merge. The first macro apply stays with the founder. The session that acts in the founder's stead is the subject of [`2026-12-03-the-parent-session-acts-in-the-founders-stead`](2026-12-03-the-parent-session-acts-in-the-founders-stead.md).
