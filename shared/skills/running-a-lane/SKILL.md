---
name: running-a-lane
description: "Use when starting, briefing, integrating or reporting on a lane, the one pull request an implementing agent carries to main: the base, the size, who owns a hotspot file, when CI is read, the report of four lines, the limit of work in progress, and the brief of a lane."
metadata:
  family: organization
  paths: "work/**, architecture/metrics/flow.csv, shared/facts/flow.cue"
---

# Running a lane

A lane is one implementing agent and the one pull request it carries to main. The rules keep the flow measured by `mise run flow:report` within its targets (`shared/facts/flow.cue`): lead time, work in progress, first-pass yield, the queue run. Decision of the founder, 2026-12-11 ([decision](../../../architecture/decisions/2026-12-11-flow-is-measured-daily-against-targets.md)). The sequence of a lot that a lane follows is `skills/running-a-lot/SKILL.md`; where its rule 1 sizes a lot large, a lane stays small, by that decision.

## Use this when

- Starting a lane, or writing the brief of one.
- Choosing which lane changes a file that many changes touch.
- Reading CI, or reporting what a lane did.

## Rules

1. **The base is main, and only main.** A lane branches from `origin/main` and opens one pull request into main; it merges `origin/main` whenever main moves and never merges another feature branch. Not: a pull request stacked on another one; the queue squashes, so a stack lands its base twice and conflicts with itself.
2. **A lane is small enough to merge the same day.** It changes one coherent thing that lands within the target of lead time, a median under 4 hours from opened to merged; more work is more lanes, one after the other, each switched off until whole (`skills/integrating-continuously/SKILL.md`, rule 5).
3. **One lane per hotspot.** A file that most changes touch (the facts of `shared/facts/`, a generated file, a list every change appends to) is changed by one lane at a time; the driver names it in the brief of that lane and in the forbidden paths of the others. A generated or lock file is written again by its tool, never resolved by hand.
4. **CI is read once, on the event.** After a push the lane waits for the run to end and reads its result once, in the background, at most once every 15 minutes; never in a loop of polls. A red run is triaged by `skills/triaging-a-failed-run/SKILL.md` before any rerun.
5. **The limit of work in progress is a fact.** At most `wip_agent_pull_requests` open pull requests of agents per repository (`shared/facts/flow.cue`); the driver starts a new lane only below it, and a lane whose pull request is open asks for nothing new.
6. **The lane never enqueues or merges its own pull request.** The driver does, after reading its report.
7. **The report is four lines:** the pull request and its number; the state of CI with the run; what is left, each with its reason; what only the founder can do, if anything (it also goes to `mise run founder:report` as a record labelled `waiting-founder` or `founder-browser`).
8. **The session runs `mise run founder:report` at the start of every day** and brings its list to the founder in chat, numbered, each line with its one command.

## The brief of a lane

Copy the headings and fill each; one that does not apply says "none". Point to a decision, a record or a rule; never copy it.

- **Lane**: its name, the branch `feat/<slug>` from `origin/main`, and the one pull request into main.
- **Goal**: the outcome in one paragraph, with the founder's words when a decision asked for it.
- **Owned paths**: the globs the lane may change.
- **Hotspots**: the hotspot files this lane owns (rule 3), and those it must not touch because another lane owns them.
- **Requirements**: each new requirement, with its test and its failing companion.
- **Adopt before building**: the native tools and the alternatives to read first; the entry of `shared/facts/in-house.cue` for anything built.
- **Stop**: the point at which the lane reports instead of going on.
- **Report**: the four lines of rule 7.

## Questions to answer before proposing

- Is the base main, and does the branch hold every commit of main?
- Will this pull request merge within the target of lead time, or is it two lanes?
- Which hotspot does it touch, and which lane owns it now?
- Is the number of open pull requests of agents below its limit?

## Where the result goes

The pull request into main; the targets in `shared/facts/flow.cue`; the daily measure in `architecture/metrics/flow.csv`; a step only the founder can take as a work record with its label.
