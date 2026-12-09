---
id: "2026-12-09-the-copilot-applies-the-units-kept-out-of-the-pipeline"
date: "2026-12-09"
decided: "The copilot runs, in the founder's stead, the applies of the units that the pipeline never applies (infrastructure/bootstrap, ADR-0009, and infrastructure/monitoring, GAP-008) and the hand steps that follow them (the heartbeat handover), from the founder's session on their machine with the founder's own sign-in to gcloud (configuration cocreiamo) and gh. Each command is approved by the founder at the moment it runs. Before each apply the copilot reads the saved plan and gives the founder its summary; a plan that destroys anything stops and goes to the founder for that plan only (skills/approving-a-destroy/SKILL.md). The tasks decrypt the inputs of a unit inside the process; the copilot never prints or reads a decrypted value. This includes granting the founder's own account the organization roles an apply needs (for the break-glass entitlement: Privileged Access Manager admin and security admin), each grant shown before it runs."
words: "«non far applicare a me ti approvo i comandi fai tutto tu» (answering the copilot's two questions: whether the founder would apply by hand the bootstrap unit, for the break-glass entitlement and the identity of the restore drill, and the monitoring unit with the heartbeat handover)"
supersedes: none
alternatives:
  - "The founder applies the units kept out of the pipeline by hand: not chosen, the founder wants the copilot to run them and approves each command."
  - "The pipeline applies them: not chosen, ADR-0009 keeps the bootstrap out of the pipeline because the pipeline stands on it, and GAP-008 keeps monitoring out because the read-only key cannot read a check back."
authorises:
  - "apply-live:infrastructure/bootstrap"
  - "apply-live:infrastructure/monitoring"
scope: "the units infrastructure/bootstrap and infrastructure/monitoring of this repository, their handover tasks, and the IAM roles of the founder's own account that their applies need, from the founder's session on their machine"
class: "plan and apply with no destroy, each command approved by the founder as it runs"
end: "until revoked"
applied_in:
  - "infrastructure/bootstrap"
  - "infrastructure/monitoring"
recorded_by: copilot
---

The end `until revoked` is the copilot's reading of «fai tutto tu», to be corrected by the founder. The earlier authorisation of 2026-12-04 ([decision](2026-12-04-the-copilot-runs-the-bootstrap-in-the-founders-stead.md)) ended with its event; this one does not widen it to the pipeline's units, which stay applied by the pipeline.

undo: a later apply restores the previous resources; a role granted to the founder's account is removed with one IAM change.
