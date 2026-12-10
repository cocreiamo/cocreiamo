---
name: responding-to-an-incident
description: "Use when something in production, the pipeline or an agent job is broken, anomalous or exposed: record it, contain it, restore service, then write the postmortem in architecture/."
metadata:
  family: organization
  paths: "work/**, postmortems/**"
---

# Responding to an incident

An incident is an unplanned interruption or degradation of a service, or an anomaly of an agent job (a refused action worked around, an unexpected push, a leaked value). The method follows ISO/IEC 20000-1:2018 8.6 (clause numbers only, no text copied): record and classify, prioritize, escalate, resolve, close, and review a major incident afterwards.

## Use this when

- A service, a pipeline, a release or a job fails in a way nobody planned, or something that should be private may have been exposed.
- An agent job did something outside its record (the operating model asks an incident record for every anomaly).

## Rules

1. **Record first, in one line, before any fix.** A work item of type `incident` in the `work/` of the owning repository: what is seen, since when, who noticed; severity from impact and urgency (ISO/IEC 20000-1:2018 8.6.1 a and b). Every later action is a line of its `## Log`.
2. **Contain before diagnosing.** Stop the damage with the cheapest reversible action (kill switch, disabling a workflow, revoking a token, pausing a job); say what was done and how it is undone. A containment that is a one-way door waits for the founder (`skills/crossing-a-one-way-door/SKILL.md`).
3. **Restore by the known good, not by the new idea.** Revert or redeploy the last good state through the pipeline; a fix of the cause is a separate work item. Never hide the incident by deleting evidence or rewriting history.
4. **Escalate by severity.** A major incident (service down, data or secret exposed, one-way door crossed by mistake) is raised to the founder at once through a decision request or the router; the organization names who manages it (ISO/IEC 20000-1:2018 8.6.1 c and the paragraph on major incidents).
5. **A secret that may have been exposed is revoked first and explained after.** Rotation is part of containment, not of the postmortem.
6. **Close only with the service restored and the record updated** with the actions taken (ISO/IEC 20000-1:2018 8.6.1 d, e).
7. **A major incident, and any incident whose class recurred, gets a postmortem** in `postmortems/` of `architecture/`, file `<date>-<slug>.md` (naming class `postmortem`) from `references/templates/postmortem.md` (front matter `state`, `incident`, `protection`; a closed one names its protection, `mise run records:check`), opened within two working days and closed only when a protection exists. It holds: what happened (timeline from the record's Log), impact, the cause with each link marked READ or ASSUMED (`principles/designing.md`, item 15), what was contained and restored, the corrective action (a mechanism, not a reminder) as a work item, and its effectiveness review with a date (ISO 9001 10.2 as reproduced by ISO 90003:2018; `skills/learning-cycle/SKILL.md`, rule 7). Blame no person; name roles.
8. **The postmortem is public text:** no secret, no subtenant's real name, no name or address of a person (`principles/secret-if-it-fails-when-known.md`).
9. **A closed incident leaves a trace of what it taught:** a postmortem that names it, a learning that cites it, or a line of its Log `no postmortem needed: <reason>` of at least three words (`mise run records:check`, `everyClosedIncidentHasAPostmortemALearningOrAReason`). The first of the three is rule 7; the line is for an incident that was neither major nor recurring. A periodic review reads these (`architecture/risks/README.md`).

## Questions to answer before proposing

- Is it recorded, and is the severity stated with its impact and urgency?
- What is contained, and how is it undone?
- Which protection will make this class impossible, and when is its effectiveness reviewed?

## Where the result goes

The incident record in `work/`; the postmortem in [`postmortems/`](../../../architecture/postmortems); the class counted in the next wave close.
