---
id: "2026-12-03-the-agent-system-depends-on-one-vendor-and-one-subscription"
title: "The agent system depends on one vendor and one subscription"
type: risk
state: open
owner: platform
created: "2026-12-03"
links:
  - "decisions/2026-12-03-the-agent-system-is-vendor-neutral.md"
  - "strategy/operating-model.md"
---

# The agent system depends on one vendor and one subscription

## Risk

The agents run on the founder's subscription and on one model family; the AI assistant shares that quota with the founder's other work ([operating model](../strategy/operating-model.md)). A change of terms, a price, a quota or an outage of the vendor stops the factory. The decision that the agent system is vendor-neutral ([record](../decisions/2026-12-03-the-agent-system-is-vendor-neutral.md)) treats this as a design constraint: Claude Code is one adapter among others.

## Impact and likelihood

Impact high, likelihood low: the work lives in git and a restart is possible. Approved by the founder, 2026-12-03 evening («si»).

## Treatment plan

The neutrality is kept: the source of the agent definitions stays neutral and the adapters are generated from it. A second adapter is not built, and the risk stays open until the founder decides whether one is needed.

## Review

Whether the treatment worked is reviewed in the cycle of the register ([`README.md`](README.md)): to confirm by the founder.
