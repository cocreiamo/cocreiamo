---
type: decision-request
state: open
owner: founder
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
scope: architecture
satisfies: none
satisfies-reason: "a decision request; each line names the record it unblocks"
outcome: record
links:
  [
    "work/2026-12-04-protect-the-main-branch-of-the-public-monorepo.md",
    "work/2026-12-04-turn-on-private-vulnerability-reporting.md",
    "work/2026-11-29-naming-toml-the-branch-wave-formula-cannot-exist-beside-its.md",
    "work/2026-12-03-check-that-a-closed-postmortem-names-its-protection.md",
  ]
touches: ["work/**"]
---

# Decision request: the doubtful cases of the night backlog triage

## Description

The night of 2026-12-04 closed what was done or obsolete and built what needed no decision. These are the cases that need the founder. Answer `yes` or `no` per line; `yes` takes the recommendation.

| #   | What is decided                                                                                                                                                                                | Recommendation                                                                                                                                       | Undo                                       | Cost                          |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------ | ----------------------------- |
| 1   | The public monorepo has no rule on its main branch (read 2026-12-04): its ruleset is written in source-control but disabled while the repository is listed as waiting for its history.         | Enable it: pull request, the required check, merge queue, no force push or deletion, signed commits; the copilot merges through the queue after.     | undo: list the repository as waiting again | one apply; merges take longer |
| 2   | Private vulnerability reporting is off, while SECURITY.md sends reporters to it.                                                                                                               | Turn it on for the public monorepo (a repository setting).                                                                                           | undo: turn it off                          | none                          |
| 3   | The legal pages of the site name the sole proprietorship, which carries the founder's name, while the rule allows a person's name only in licence texts.                                       | Add the legal name of the controller in the legal pages of the site as the second exception of the rule, because the law asks the controller's name. | undo: a later decision                     | none                          |
| 4   | The branch-wave formula `<integration branch>/w<n>-<slug>` cannot exist beside its integration branch; the claims use `work/<record>` today.                                                   | Drop the classes of wave branches from the naming register; claims stay `work/<record>`.                                                             | undo: add the class back                   | none                          |
| 5   | A closed postmortem should name its protection, but the form of a postmortem has no fields yet.                                                                                                | Give the postmortem template front matter `state`, `incident` and `protection`, then the check follows.                                              | undo: remove the fields                    | one small change              |
| 6   | Five records ask to change skill text (one-way-doors patterns parsed as words, the guillemet scope of the spell check, judges' notes, facts about packages, the pointer to allowed providers). | The copilot drafts the five changes in one pull request and the founder reads it, since skills are the founder's door.                               | undo: revert the pull request              | one review                    |
| 7   | Scorecard and the Best Practices badge count only a second human's approval.                                                                                                                   | Accept the gap while the organization has one maintainer, and record it.                                                                             | undo: name a reviewer later                | none                          |
| 8   | A passing patch update proposed by Renovate waits for a person.                                                                                                                                | Keep the person: no automerge until the main branch rule of line 1 is active.                                                                        | undo: a later decision                     | none                          |
| 9   | The shared leg of ci.yml stays within its 300 s commit budget (R23): it now takes 316 s and is cancelled, with the checks of this pull request added.                                          | Run the shared tests in parallel processes with pytest-xdist (running-tests rule 5), rather than raise the budget.                                   | A later change of the test task.           | One new test dependency.      |

## Log

- 2026-12-04T08:30Z opened by copilot / parent-session (opus)
- 2026-12-04T07:20Z copilot / parent-session (opus): line 9 added: the shared leg of ci.yml went past its budget twice (316 s, cancelled) with the checks of pull request 11; the language check was made to read only the files it judges, which was not enough.
