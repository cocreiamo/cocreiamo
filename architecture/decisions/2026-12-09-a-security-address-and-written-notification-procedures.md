---
id: "2026-12-09-a-security-address-and-written-notification-procedures"
date: "2026-12-09"
decided: "security@cocreiamo.com is the address for reporting vulnerabilities, an alias of the founder for now, and is written in SECURITY.md. Written notification procedures exist for the CRA (early warning within 24 hours, notification within 72 hours) and for a GDPR personal data breach (72 hours)."
words: "«si … con security@cocreiamo.com come alias per ora»"
supersedes: none
alternatives:
  - "Only the private vulnerability reporting of GitHub: not chosen, the CRA and the right shape ask for a contact outside one platform."
  - "Wait to have a team: not chosen, the alias costs nothing and never needs redoing ([principle](../../shared/principles/the-right-shape-from-day-zero.md))."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "SECURITY.md"
  - "infrastructure/configured-by-hand.yaml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

SECURITY.md names the address in the same change. The alias is created in the Google Workspace admin console, which is configured by hand ([ADR-0012](../../infrastructure/configured-by-hand.yaml)); it is listed there. The procedures follow [the skill on handling a reported vulnerability](../../shared/skills/handling-a-reported-vulnerability/SKILL.md) and [on responding to an incident](../../shared/skills/responding-to-an-incident/SKILL.md). Time limits from the CRA (Art. 14) and the GDPR (Art. 33) are unverified until read from the texts.

## Undo

A later decision of the founder supersedes this one; the address can be redirected to a team without changing it.
