---
name: approving-a-destroy
description: "Use when a destroy of live resources through the pipeline needs the founder's approval: what the approval must show, whom it covers and where it is recorded."
metadata:
  family: organization
  paths: "decisions/**"
---

# Approving a destroy

Moved whole from rule 10 of `skills/recording-decisions/SKILL.md`, which keeps a pointer under the same number, so that the two skills stay within their budgets. The doors in general are `skills/one-way-doors/SKILL.md`.

## Use this when

- A plan of the pipeline would destroy live resources.
- Recording or citing the founder's approval of such a plan.

## Rules

1. **A destroy of live resources through the pipeline** is approved by the founder for that plan, wherever they give it (on the hosting platform or in the platform's session); an agent may then carry it out, naming the approval. All of: (a) a standing or general authorisation never covers a destroy; (b) before asking, the agent reads the saved plan and shows what will be destroyed, with addresses and counts; (c) the approval counts only if it answers a message that showed that list, and a general yes to a message that also holds other matters does not; (d) it is for that plan only, and does not carry to another plan or session; (e) the approval comment on the platform names the actor as an agent and quotes or dates the founder's approval; (f) the destroy and its approval are recorded as a decision or in the record of the apply, by the existing mechanism.
2. **An apply, destroy or not, is approved only when** the totals and changed attribute names of the saved plan match the public summary, read with the plan-show task; after it, read the object back from the platform API (learning `2026-11-28-apply-approval-and-read-back`).

## Questions to answer before proposing

- Did the approval answer a message that showed the list of what is destroyed?
- Is it for this plan only?

## Where the result goes

The record of the apply, or a decision in [`decisions/`](https://github.com/cocreiamo/architecture/tree/main/decisions).
