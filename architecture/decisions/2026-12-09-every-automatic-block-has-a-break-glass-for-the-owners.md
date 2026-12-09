---
id: "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"
date: "2026-12-09"
decided: "Every block the platform applies by itself (an egress policy that refuses a destination, a ruleset, a required check, the merge queue) keeps a way out for the owners of the organization that does not go through the path it blocks, and leaves a trace in the audit log. Until the egress of the CI is blocked, Harden-Runner stays in audit mode and a new destination raises an alert instead of a refusal."
words: "«ricorda breakglass deve sempre essere possibile almeno per noi come proprietari org no?»; on the egress policy: «ok preferisco restare in osservazione, ogni nuovo indirizzo manda alert ma non blocchiamo ancora per adesso.»"
supersedes: none
authorises: []
scope: "the organization's repositories, their workflows and rulesets"
alternatives:
  - "No break-glass, every change through a pull request: not chosen, a block that breaks the checks would also block the pull request that removes it."
  - "A standing bypass of the rulesets for the owners: not chosen, a bypass used every day stops being an exception; the way out is used only when the normal path is blocked, and is logged."
  - "Block the egress now, with the destinations of one run each: not chosen, one run does not list every destination and the first blocked run would turn red."
applied_in:
  - ".github/workflows/ci.yml"
  - "infrastructure/configured-by-hand.yaml"
recorded_by: copilot
---

## Decision

1. **A way out that does not cross the block.** A block that the platform applies by itself is designed with its break-glass: the owners of the organization can lift it from a place the block does not reach. For an egress policy, the policy is read from a repository variable that an owner changes in the settings, so no pull request (whose checks the block may break) is needed. For a ruleset, the owners can change it in the settings; the next apply of the infrastructure restores it from code.
2. **Logged and short.** Every use of a break-glass is in the organization's audit log, and the change it made is reverted, or turned into code by a pull request, once the normal path works again.
3. **Egress of the CI: observe, alert, not block, for now.** Harden-Runner stays in audit mode. A destination never seen before raises an alert; blocking needs a later decision, with the destinations of several complete runs of each workflow and the break-glass of point 1 in place.
