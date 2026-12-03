# Portfolio

The investments of the organization: one file per epic, with its scope agreement and budget, each linking the strategic theme of `strategy/` it serves. The features of an epic are the product backlog items of the product repositories, each linking its epic (`strategy/operating-model.md`). This folder is the portfolio level of the work chain: epic, feature, work item.

Changes here are decided by the founder (see `.github/CODEOWNERS`).

## The epic file carries the allocation and the closure

An epic is the one record of an investment. It keeps the form it has and takes three sections; there is no separate record for an allocation, a redirection or a closure (ISO/IEC/IEEE 12207:2026, clauses 6.2.3 and 6.3.1).

- `## Performance criteria`: what makes the investment succeed, in measures that can be read (the measures of the way of working or the business measure it serves), never a target the founder has not set.
- `## Allocation`: one line per allocation, each with what is given (people-time, a budget, platform capacity), how much, until when, and the decision that grants it. A new line supersedes the earlier one without erasing it.
- `## Closure`: empty while the epic runs. A redirection is a new allocation line that says what changed and why; a termination or a closure is written here with its date, the reason, what is kept and the decision. The `state` of the epic says it is closed.

An investment for a client is the same epic, with a codename and never a real name (`strategy/life-cycle-records.md`, Supply).
