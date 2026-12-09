---
id: "2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches"
date: "2026-12-09"
decided: "The reorganisation of the organization runs in six phases, in order, each starting only when the previous one is closed: (1) close what is open (the existing pull requests merge, the disk clean-up runs, no new work is opened); (2) the paved road for working with many agents (the slot queue, the lanes, the remote cache, the batches and the kanban limits), written as requirements with their tests; (3) the target shape, design only, approved by the founder (an audit of the structure against screaming architecture, ports, adapters, paved roads and the list of outliers, and the plan of the single mechanism: OSCAL catalogs, items linked to requirements, the 361 controls as requirements); (4) the refactoring (structure and single mechanism put in place, the 1,168 items imported already linked to their requirements); (5) the controls, paved roads first, then almost complete, then partial, then missing; (6) the start of anima, only after the founder's explicit approval, when the weekly readiness report shows zero debt (the report is evidence, not the trigger). Rules that always hold: large batches where verification is the cost (the batch-size law), so one pull request carries a whole control and not one item, and the queues test several pull requests together (Trunk on the private monorepo with a target batch of 4, set on 2026-12-09, and the same for GitHub's merge queue of the public monorepo, set in the infrastructure code); at most 3 controls in implementation at a time, a new one starting only when one is finished; a control is finished when its requirement is written, its test was seen to fail and then to pass, its implementation is merged and the weekly readiness report shows the linked items met; on the founder's machine (16 threads, 14 GB of memory) up to 40 agents that only read and write text, 3 implementing agents each owning a disjoint set of folders (a lane), at most 2 local Bazel builds at a time through a slot queue, and full checks in CI with the remote build cache (services/build-cache) connected."
words: "«si ok», to the rules and the six phases, with «ma ricorda dato che si paga il lotto per la legge dei lotti, se il collo di bottiglia è la verifica e non la scrittura di codice, devi fare lotti piu grandi» and «via ad anima solo post mia approvazione tutto resto si»"
supersedes: none
alternatives:
  - "One pull request per item (1,168 items, 361 controls): not chosen, the cost is the verification of each pull request, not the writing, so small batches multiply the cost the founder named."
  - "Start anima in parallel with the refactoring: not chosen, the founder wants anima only after their own approval, with zero debt; the earlier records already make it a condition."
  - "More than 3 controls in implementation, or more than 3 implementing agents: not chosen, the lanes are disjoint folders and the machine has 16 threads and 14 GB of memory, so a fourth would wait for the others or share a folder."
  - "More than 2 local Bazel builds at a time: not chosen, memory (14 GB) is the limit; the full checks run in CI with the remote cache."
  - "Start the design of the target shape (phase 3) before the paved road (phase 2): not chosen, the design needs the lanes and the queues to be built by many agents at once."
applied_in:
  - "work/2026-12-09-write-the-requirements-of-the-slot-queue-for-local-builds.md"
  - "work/2026-12-09-write-the-requirements-of-the-lanes-of-the-implementing-agents.md"
  - "work/2026-12-09-write-the-requirements-of-the-remote-cache-for-many-agents.md"
  - "work/2026-12-09-write-the-requirements-of-the-batches-and-the-merge-queues.md"
  - "work/2026-12-09-write-the-requirements-of-the-kanban-limits.md"
  - "work/2026-12-09-set-the-target-batch-of-the-public-merge-queue-to-4.md"
recorded_by: copilot
authorises: []
scope: "the order of the reorganisation, the sizes of the batches and the queues, the limits of work in progress and the use of the founder's machine"
class: "an order of work, a gate and a set of limits"
end: "until revoked"
---

This record builds on [the zero-debt record](2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt.md) (#123), which makes zero debt the condition of anima, and on the triage approved as recommended, `2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first` (pull request #135, not yet on the main branch when this was written; cited by its id). It adds the order of the work and the sizes of its batches; it changes neither.

The batch-size law in plain words: when the slow part is checking a change and not writing it, the cost is paid once per pull request, so fewer and larger pull requests cost less. The unit of a pull request is one whole control. The queues test several pull requests together to share one run of the checks: the target batch is 4 on the private monorepo's Trunk (set on 2026-12-09), and the same on the public monorepo's GitHub merge queue, to be set in the infrastructure code (a work record is open for it).

The founder's «via ad anima solo post mia approvazione» makes the sixth phase a gate of the founder's own: the weekly report showing zero debt is the evidence that is shown to them, and nothing starts without their approval.

undo: a later decision of the founder that changes the order, a number above or the gate of anima.
