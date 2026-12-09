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

SECURITY.md names the address in the same change. The alias is created in the Google Workspace admin console, which is configured by hand ([ADR-0012](../../infrastructure/configured-by-hand.yaml)); it is listed there. The procedures follow [the skill on handling a reported vulnerability](../../shared/skills/handling-a-reported-vulnerability/SKILL.md) and [on responding to an incident](../../shared/skills/responding-to-an-incident/SKILL.md). Read from the texts on 2026-12-09 (https://publications.europa.eu/resource/celex/32024R2847 and https://publications.europa.eu/resource/celex/32016R0679): CRA Art. 14(2) asks, for an actively exploited vulnerability, an early warning within 24 hours of becoming aware (a), a vulnerability notification within 72 hours (b) and a final report no later than 14 days after a corrective or mitigating measure is available (c); Art. 14(4) asks the same 24 and 72 hours for a severe incident. GDPR Art. 33(1): the controller notifies the supervisory authority without undue delay and where feasible within 72 hours; Art. 33(2): a processor, which the organization is for client sites, notifies the controller without undue delay, with no number of hours, so the procedure for client sites sets its own shorter time and the 72 hours are the controller's.

## Undo

A later decision of the founder supersedes this one; the address can be redirected to a team without changing it.
