---
id: "2026-12-04-the-copilot-runs-the-bootstrap-in-the-founders-stead"
date: "2026-12-04"
decided: "The copilot runs the bootstrap of the pipeline from the monorepo in the founder's stead, from the founder's session on their machine, with the founder's own sign-in to gcloud (configuration cocreiamo) and gh: the plan, the reading of the plan, and the apply of that plan, so that the federation trusts the monorepo instead of the old infrastructure repository; then it verifies one apply of the pipeline. The bootstrap tasks decrypt the inputs of the unit inside the process; the copilot never prints or reads a decrypted value. A plan that destroys anything stops and goes to the founder (skills/approving-a-destroy/SKILL.md)."
words: "autorizzo a lanciarlo in mia vece da qua."
supersedes: none
alternatives:
  - "The founder runs the plan and the apply by hand, with the copilot reading the plan: not chosen, the founder wants the copilot to act in their stead."
  - "The pipeline applies the bootstrap: not chosen, ADR-0009 of infrastructure keeps the bootstrap out of the pipeline, because the pipeline stands on it."
authorises:
  - "apply-live:infrastructure/bootstrap"
scope: "the unit infrastructure/bootstrap of this repository, from the founder's session on their machine"
class: "plan and apply of the bootstrap unit that rebinds the pipeline to the monorepo, with no destroy"
end: "event: the first apply of the pipeline from the monorepo has been verified"
applied_in:
  - "infrastructure/bootstrap"
recorded_by: copilot
---

The copilot proposed the steps (plan, reading, apply, verification of one apply of the pipeline); the founder's words authorise running them in their stead.

undo: a later bootstrap apply restores the previous trust of the federation; the apply itself is recorded in the state of the unit.
