# Records of the life cycle, without new record types

What each life cycle process leaves as a record, using the records that exist: the decision, the work record, the problem report and the entries of the Log. No new record type is made here. Where a record has no place for a fact, the fact becomes a section or a line of the record that already carries the work, and the reason is given. It answers the clauses of the [12207 profile](../compliance/README.md) named in each section. Nothing here names a client, a contract or a person: the records of real clients are in the private monorepo.

## Acquisition (6.1.1)

The register of [`allowed-providers.md`](allowed-providers.md) is the acquisition record. A line holds the need (For), the acceptance (the decision record and its date) and where the terms are kept (the provider's own terms; nothing is copied into git). A provider is added only with its decision record in the same change; one outside the register is a dispensation ([`dispensations.md`](dispensations.md)), which has an end.

## Supply (6.1.2)

For now the contract of a freelance client is a consulting engagement, each case on its own, not a standard supply agreement (the founder, 2026-12-04: [record](../decisions/2026-12-04-the-12207-profile-is-confirmed-and-freelance-supply-is-consulting.md)). The rule has four parts:

1. **One record per engagement.** It is a work item of the engagement, opened when the engagement starts and closed when it ends. Its Log is the history of the delivery.
2. **Real clients are recorded only in the private monorepo** (`cocreiamo-private`), in the folder of the client, `freelance/<client>/`. This repository never holds the record of a real client, and never a real client name; it holds only this template and this rule.
3. **The signed document, if any, is kept outside git** (where the founder keeps contracts), and the record says only where, not what it says.
4. **A tenant** has the same record when the first one exists; a tenant's agreement is then a decision of the founder and is stated here.

The template of the record, the sections of the work item that carries it:

```markdown
## Engagement

- Scope: what was agreed, in one sentence.
- Agreement: a consulting engagement; where the signed document is kept outside git (or: none, agreed by message on <date>).
- Started: <date>. Ended: <date>.

## Deliveries

- <date>: <link of the pull request or the release>, one line on what was delivered.

## Acceptance

- <date>: how the client accepted it, in one line.

## Closing

- What was handed over, and the disposal of what is switched off (the checklist of Disposal below).
```

## Analysis (6.4.6)

An analysis is made inside a decision or a work item. Its assumptions and its result are a section `## Analysis` of that record, with three lines: the need it serves (a link to the requirement, the concern or the decision), the assumptions (each one is marked unverified until read from a source) and the result. A decision without an analysis has no such section. The trace to the need is the link of the first line. The form is in the decision template and rule 15 of `skills/recording-decisions/SKILL.md`.

## Validation (6.4.11)

The criterion of acceptance of a work item is the acceptance written in its Description. The validation by users is the founder's summary of the feedback received, aggregated and without names, as one line of the Log of the work item or of the release it validates. No record is made per client and no list of users is kept in git.

## Activation (6.4.10)

The activation of an installed system is a line in the Log of the work item that closes it, when it closes a change that is applied or released: the link of the run that applied or released it, the digest or the version, and the first check that passed on the running system. The run is itself the record of the pipeline; the line points at it and says that the system did its job. The rule is rule 12 of `skills/releasing-a-component/SKILL.md`; the first line appears with the first apply or release after it ([`future item`](../../work/2026-12-06-first-activation-and-feedback-lines.md)). The status monitor ([`status`](../decisions/2026-12-03-status-portal-and-no-backstage.md)) shows whether the system stays up.

## Operation and support (6.4.12)

Monitoring is the status monitor and the heartbeats of the scheduled checks. The route of support to the users of a vertical is stated when a vertical is live; none is yet, so none is written ([`future item`](../../work/2026-12-06-support-route-to-the-users.md)).

## Maintenance (6.4.13)

A problem report is the record of a failure. Its cost and its time are read, not typed: the time from the report to its closing is its recovery time, and the cost is the numbers of its end-of-task block, both printed by `mise run metrics:report` of `shared/` (measures of the way of working, from the files and the history). The needs of maintenance are problem reports and work items like any other. Updates of dependencies are the pull requests of Renovate, counted on the platform; they are not copied here.

## Disposal (6.4.14)

A disposal is a work item (the destroy that is approved, the repository that is deleted or archived, the tenant that ends) whose Description carries this checklist, filled in. The first entry is [`the disposal of the five old repositories`](../../work/2026-12-04-disposal-of-five-old-repositories.md), 2026-12-04:

- What was removed or switched off, and where it was.
- What data was deleted, what was kept, and why each choice.
- Who accepted it: the decision record, or the approval of the destroy (`approving-a-destroy`).
- What was checked afterwards that nothing of it still runs or is still exposed.

The constraints that a disposal must meet (export of a subtenant's data, erasure, retention) are the three requirements `a-clients-data-can-leave-at-the-end`, `a-clients-data-is-erased-when-asked` and `a-clients-data-is-kept-for-a-declared-period` in `model/stakeholder/`, and the procedure [`runbooks/ending-a-client-relationship.md`](../runbooks/ending-a-client-relationship.md).

## Integration (6.4.8) and design (6.4.5)

An anomaly across two folders is a problem report with `integration: <folder>/<interface>` and a section `## Interface`; `mise run work:check` fails one without it. The scheduled check of the interfaces that two folders share waits for the first one ([`future item`](../../work/2026-12-06-scheduled-check-of-interfaces-across-folders.md)). The design of a folder is `model/design/`, allocated with `satisfy`; its three checks wait for the first one ([`future item`](../../work/2026-12-06-checks-of-the-design-place.md)).

## Incidents (6.3.8)

A closed incident has a postmortem that names it, a learning that cites it, or a line of its Log `no postmortem needed: <reason>`; `mise run records:check` fails otherwise (`everyClosedIncidentHasAPostmortemALearningOrAReason`). The quarterly review of [`risks/`](../risks/README.md) reads them.
