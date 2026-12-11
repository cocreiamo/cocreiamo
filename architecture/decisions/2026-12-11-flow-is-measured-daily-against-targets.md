---
id: "2026-12-11-flow-is-measured-daily-against-targets"
date: "2026-12-11"
decided: "The flow of the work through the pull requests of both monorepos is measured every day from one bounded, cached read of GitHub: lead time from a pull request opened to merged (median and 85th percentile), work in progress (open pull requests of agents, by age), first-pass yield (merged pull requests with no failed required run and no ejection), queue ejections and their cause, CI failures by cause (rate limit, GitHub server error, flaky, real), the duration of a queue run, and the work records that wait on the founder. The targets are facts: lead time median under 4 hours, at most 5 open agent pull requests per repository, first-pass yield at least 80%, a queue run of at most 5 minutes, failures caused by the infrastructure under 2%. A target missed two days running opens one work item. The daily run writes one flow line and the monthly review carries the month. A founder preflight lists in one go what only the founder can do, each with its one command, and the session runs it at the start of every day. How a lane works (base main only, small pull requests, one lane per hotspot file, CI read once on the event, a report of four lines, the limit of work in progress) is a skill with the brief of a lane."
words: "«si … mi serve quindi … per tutto mi fai un piano to-be ideale omnicomprensivo da fare subito, sia per pubblico che privato»"
supersedes: none
alternatives:
  - "Weekly measures only, in the existing series: not chosen, a queue that loses a day to a flaky test is seen a week late, and the series is of the work records, not of the pull requests."
  - "github/issue-metrics as the reader: not chosen, it reports the time to close as Markdown and none of the queue, the required runs or their causes; two reads of the same pull requests would be two sources."
  - "The DORA report of pull request 121 as the reader: not chosen as it stands, it reads the same merged pull requests in Python; its lead time is to take this read rather than make a second one."
  - "Targets as numbers in the code: not chosen, a target is a fact the founder may change, so it lives in shared/facts/flow.cue."
applied_in:
  - "shared/facts/flow.cue, shared/tools/src/lib/flow.ts, shared/tools/src/bin/flow-report.ts"
  - "shared/tools/src/lib/founder.ts, shared/tools/src/bin/founder-report.ts"
  - "mise.toml: tasks flow:report and founder:report; the due workflow (.github/pipeline/schedules.cue)"
  - "architecture/metrics/flow.csv; architecture/tools/src/review.ts"
  - "shared/skills/running-a-lane/SKILL.md"
recorded_by: copilot
---

The words are the founder's, said in Italian on 2026-12-11 and relayed to the copilot with their elisions, in answer to the measurement of the flow of that day: CI in the merge queue took about 7 minutes and the queue builds five entries at once, yet flow was lost to a flaky test that ejected whole groups, to merges that left the other open pull requests in conflict on the files every change touches, to pull requests nobody updated and queued again, to rules found only in CI, and to stacked pull requests under a queue that squashes. The plan, the measures and the targets above are the copilot's proposal, which the founder approved with those words.

## What follows

- The task `founder:report` is the preflight. The founder's plan named it `founder:preflight`; `preflight` is not a standard verb of `taskNamesUseAStandardVerb`, so the standard verb `report` is used until the founder decides otherwise.
- The private monorepo measures the same way: its pull requests are read by the same run, its queue is Trunk's (its runs on `trunk-merge/` branches), and its records waiting on the founder are read by a run of its own.
- `running-a-lot`, rule 1, sizes a lot large for the cost of starting an agent; a lane is one pull request kept small enough to merge within the target of lead time, by this decision.
