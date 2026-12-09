---
id: "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"
date: "2026-12-06"
decided: "The founder approved, as written in chat, twenty-three answers: eleven on the factory requirements (A1-A11), six on the requirements model (B1-B6) and six on the platform (C1-C6). Each answer closes the case by design where it can, rather than by a rule to remember. The factory stays unbuilt until a separate yes."
words: "«tutto si come scritto qui sopra.» (to the proposal A1-A11, B1-B6, C1-C6); earlier, on the same proposal: «forse serve un pianificatore a livello di coordinamento per la scheda lavoro. capire quando si è vicolo cieco», «quota uso non esiste a parte fable che non useremo in modo autonomo», «non sono sicuro sia una buona idea mettere parole che non sono state dette», «come risolvere by design l'eventualità? poniti questa domanda per tutto resto.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "A standing planner over the whole backlog: not chosen, the founder plans with the copilot; the planner lives inside each record."
  - "The platform writes a failing verdict in the judge's name when the judge's runner is lost: not chosen, it puts words in the judge's mouth; a missing verdict already blocks the merge."
  - "Revoke a secret that appears in a job log: not chosen, the agent job holds no lasting credential, so there is nothing to revoke."
  - "An exception to the guard for the preview job on pull requests: not chosen, a second job started after the build and running only code of the default branch publishes the preview."
  - "Availability of the founder's assistant of 99 percent: not chosen, the assistant lives on a personal machine that sleeps; no message is lost while it is unreachable instead."
applied_in:
  - "work/2026-12-03-process-and-risk-review-cycle.md"
  - "work/2026-12-06-nightly-backup-of-the-organization-to-r2.md"
  - "architecture/model/compliance/iso-iec-ieee-12207-2026"
recorded_by: copilot
---

## Decision

### A. The factory (requirements only; nothing is built before a separate yes)

1. **Planner inside each record.** No standing planner over the backlog. Before work starts, a fresh-context step reads the record and writes a plan (steps, files, verification, stop conditions); after each attempt it decides continue, replan or stop. A record stops as a dead end on any of: the same failure in two attempts in a row; an attempt that makes no further check pass; finishing would touch files outside the record's touches; a permission or a piece of information the agent cannot obtain is missing; the record conflicts with a rule. A dead end returns the record to the founder with the signal that stopped it.
2. **No quota.** No requirement shares a usage quota and no cool-down after a quota refusal. The daily cap on runs stays, as a brake against a runaway, not as a quota.
3. **Destinations.** An agent job reaches only the model service, the forge and the package registries, listed in one file of the repository. For the first week every other attempt is reported, not refused; at the end of the week each report becomes a line of the list with its reason or a design error to fix; refusal starts at a date written before the first run.
4. **A silent judge.** With no verdict the pull request never merges. The platform records, in its own name, the fact that the judge did not answer, starts the judge once more, and on a second silence returns the record to the founder. Nobody writes a verdict in the judge's name.
5. **Every start counts.** Every start of a record counts toward its attempt limit, whatever the cause; at the limit the record becomes blocked with the last error seen and returns to the founder. No cause is classified.
6. **No lasting credential in an agent job.** The agent job reaches the model through a federated identity that issues a permission valid for less than an hour and only for the model; a value that appears in a log has expired or expires at the end of the job. Whether the model runs this way inside the forge's jobs is to be verified before design.
7. **Founder review on governance paths.** A rule of the forge requires the founder's review on every change to the governance files, whoever the author, before any agent is built.
8. **The research boundaries are adopted** as the founder's: the agent job holds only access to the model; a separate job publishes; an automated account is recognised by its permanent identifier, not its name; a change to the agents' rules runs only with the founder's approval.
9. **Generated paths** a record may touch are listed once in the factory policy.
10. **Starting figures**, kept in one file and revised on measurements after two weeks: 50 runs a day (brake), 60 turns a run, 90 minutes a job, 3 attempts a record, 5 minutes to stop after the switch.
11. **The seven concerns** of the factory are confirmed: a stolen credential, an agent that changes itself, colliding work, untrusted instructions, unjudged changes, an agent that does not stop, a vendor that stops. Parallel work without conflicts is folded into colliding work.

### B. The requirements model

1. **New concerns:** the secrets and pipelines cannot be taken; only what passed the checks is released; the checks give the same result on every machine; backups are proven; records are not altered; whoever judges a change is independent of whoever wrote it. The per-file licence stays unframed for now.
2. **Inspections not yet done** go to a list of inspections to do, like tests not yet written; a record is written only after a real inspection; the set check runs again on the architecture model.
3. **Three rewordings** in the architecture model stand ("its own heading", no "good", "checks within the budget of the commit moment").
4. **Splits:** "no memory outside git", "a client's data leaves with them" and "a client's data is erased when asked" each become two requirements.
5. **Encryption at rest** stays wide, with its gap declared.
6. **The assistant:** no message is lost while the assistant is unreachable; it waits in a queue and arrives within minutes of the assistant's return. This replaces 99 percent availability.

### C. The platform

1. **Previews:** the job started by a pull request builds the site with no secret and leaves it as an artifact; a second job, started after it and running only code of the default branch, holds the key and publishes to the preview bucket. No exception to the guard.
2. **Encryption key of the client-site backups:** generated by the copilot without showing it; the public part goes into the backup flow, the private part encrypted among the secrets of the private monorepo, used only by the restore drill.
3. **The nightly backup of the forge** covers every repository, read only.
4. **Monthly review of processes and risks:** a scheduled job prepares it (measures, open risks, gaps, changes) and the copilot brings it to the founder in chat.
5. **Security training:** for agents, the skills updated after each incident; for the founder, twenty minutes in chat every three months on new risks.
6. **Promotion of a risk class:** after 20 changes in a row of that class merged with no revert and no defect missed by the judge; the first incident demotes it. A starting figure, to be measured.
