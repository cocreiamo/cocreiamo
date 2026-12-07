# Risks

One file per risk, each with an owner (a role) and a treatment plan, and a review of whether the treatment worked. The risk kinds include risks of the agent system and its AI impact (`strategy/operating-model.md`, kinds of management). A risk is written only when a decision, a work item or the operating model already names it; none is invented here.

## Register

| Risk                                                                                                                                         | Title                                                                              | Owner    | State |
| -------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | -------- | ----- |
| [`the-organization-depends-on-one-person`](2026-12-03-the-organization-depends-on-one-person.md)                                             | The organization depends on one person                                             | founder  | open  |
| [`the-agent-system-depends-on-one-vendor-and-one-subscription`](2026-12-03-the-agent-system-depends-on-one-vendor-and-one-subscription.md)   | The agent system depends on one vendor and one subscription                        | platform | open  |
| [`the-session-acting-in-the-founders-stead-concentrates-powers`](2026-12-03-the-session-acting-in-the-founders-stead-concentrates-powers.md) | The parent session acting in the founder's stead concentrates the founder's powers | founder  | open  |
| [`the-ai-assistant-is-reachable-from-outside`](2026-12-03-the-ai-assistant-is-reachable-from-outside.md)                                     | The AI assistant is reachable from a chat channel and may be manipulated           | founder  | open  |
| [`the-agpl-of-the-core-may-reach-ee`](2026-12-03-the-agpl-of-the-core-may-reach-ee.md)                                                       | The AGPL of the core may reach the ee/ modules                                     | founder  | open  |
| [`a-provider-outside-the-allowed-list-stays-beyond-its-end`](2026-12-03-a-provider-outside-the-allowed-list-stays-beyond-its-end.md)         | A provider outside the allowed list stays beyond its end                           | founder  | open  |
| [`a-private-repository-has-no-merge-queue`](2026-12-03-a-private-repository-has-no-merge-queue.md)                                           | A private repository has no merge queue on the current plan                        | platform | open  |

## Review cycle

- The founder with the copilot reviews the whole register once a quarter, and a risk at once when its treatment's work item is closed or a decision touches it.
- A review confirms, for each risk, the impact and the likelihood (a record says "to confirm by the founder" until it has been confirmed; all seven are confirmed), whether the treatment worked, and whether the state stays open or becomes closed. A closed risk stays in the register as history.
- A scheduled job prepares each month a record of the measures, the open risks, the gaps and the changes of the month (`mise run review:generate`, workflow `review.yml`), which the copilot brings to the founder; the quarterly meeting reads the three records of the quarter.
- The review is recorded in the Review section of each risk, with the date, and opens a work item for each treatment that is missing.
- A new risk is added to the register when it is recorded; the owner is a role, never a person.

The cycle is the one proposed with the profile of ISO/IEC/IEEE 12207:2026 (process 6.3.4); the first review is part of [`process-and-risk-review-cycle`](../../work/2026-12-03-process-and-risk-review-cycle.md).

## The quarterly review is also the review of the processes

The same quarterly meeting of the founder with the copilot reviews whether the processes fit (ISO/IEC/IEEE 12207:2026, clauses 6.2.1, 6.2.5 and 6.3.8); there is no second cycle. Besides the register, it reads three things and writes what it decides in the review of the risk or in a decision:

1. The measures of the way of working, as `mise run metrics:report` of `shared/` prints them: change lead time, deployment frequency, change failure rate, recovery time, rework rate, rejected verdicts and cost per work item. A measure that worsens over two periods opens a work item to find its cause.
2. The failures of the checks of the period: the failed runs that the test sheriff triaged and the flaky tests that expired.
3. The incidents of the period: each has a postmortem or a learning, or a line that says it needed none (`mise run records:check` fails an incident without one). A postmortem is closed only when a protection exists.

The review is dated in the Review section of each risk it touches; a process that does not fit becomes a decision or a work item, never a silent change.
