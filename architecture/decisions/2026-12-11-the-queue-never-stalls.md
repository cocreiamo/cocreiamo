---
id: "2026-12-11-the-queue-never-stalls"
date: "2026-12-11"
decided: "Pull requests flow to main by adopted tools, not by our own: Trunk Flaky Tests detects and quarantines flaky tests; GitHub's merge queue already tests each pull request with main, so no keeper of ours updates branches; every pull request targets main and agents keep at most five open per repository (two small checks, which nothing native covers); unfinished work lands on main behind an OpenFeature flag or an abstraction, never in a stack; every work record still to be done carries its cost of delay and the index is in WSJF order."
words: "«si … mi serve quindi … per tutto mi fai un piano to-be ideale omnicomprensivo da fare subito, sia per pubblico che privato»; «tutto ciò lo stiamo facendo COME DOVREMMO FARLO? banalmente flaky test, custom o adottare modo di farlo?»; «si adotta … ciò che puoi»"
supersedes: none
authorises: []
alternatives:
  - "Our own register of flaky tests (tests/flaky.toml) with a retry reporter for Vitest: retired; it is the custom path the founder asked to replace, it saw only Vitest and needed a person to write each entry. Trunk Flaky Tests reads the JUnit results of every run, finds the flaky tests by their history, and quarantines them at the upload (https://docs.trunk.io/flaky-tests, read 2026-12-11)."
  - "A keeper workflow of ours that merges main into every open pull request and requeues them: not built; the merge queue tests each entry on top of main (https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue, read 2026-12-11), so a branch behind main needs no update, and only a conflict blocks, whose cause the lane of the hotspots removes."
  - "A maintained action that updates branches (for example chinthakagodawita/autoupdate): not needed for the same reason, and it stops at a conflict."
  - "Retry every failing test until it passes: not chosen, a rerun is not a fix (skills/running-tests, rule 14)."
  - "A flag service (LaunchDarkly, Flagsmith, Unleash): not chosen while flags are few and change with a commit; OpenFeature is the standard API (CNCF), so a provider that reads the flags declared in CUE is replaced by a service without changing a call site (https://openfeature.dev/specification, read 2026-12-11)."
  - "Backlog.md for the cost of delay: not used, work/ is not a Backlog.md board and Backlog.md has no numeric fields of its own for value, time criticality, risk and size."
applied_in:
  - "shared/facts/flow.cue"
  - ".github/pipeline/checks.cue"
  - "shared/tools/src/lib/flow.ts"
  - "shared/tools/src/bin/flow-check.ts"
  - "shared/core/src/work.ts"
  - "shared/core/src/flags.ts"
  - "shared/facts/repositories.cue"
recorded_by: copilot
---

## Context

Measured on 2026-12-11: a run of the merge queue takes about seven minutes and the queue builds five entries in parallel, yet pull requests waited for hours. Five causes: a flaky test ejected whole groups of the queue; every merge left the other open pull requests in conflict on the same files; nobody updated and requeued them; rules showed only in CI; and stacked pull requests met the squash queue. Asked whether this was being done as it should be, custom or adopted, the founder answered «si adotta … ciò che puoi».

## Decision

1. Flaky tests by adoption. The jobs that only run tests (the tests of `shared/` and the affected Bazel targets) write JUnit results and upload them with Trunk's uploader action, pinned by commit, with the two CLIs it installs pinned by version (`shared/facts/flow.cue`). Detection and quarantine are Trunk's: a run whose every failed test is quarantined passes; a run with any other failure, or a failure that is not a test, fails as before. While the test collection is not created in the Trunk app, the upload step is generated but never runs, and a failed test fails the job as today. `tests/flaky.toml` and its check are retired.
2. No keeper of ours. The repository allows updating a branch from the pull request (`allow_update_branch` in `shared/facts/repositories.cue`, generated into the input OpenTofu reads and applied by the founder's own sign-in, never from a session). A branch behind main needs nothing; a conflict is resolved by the author, and the hotspot lane removes the files that cause them.
3. A pull request whose base is not main fails its check (`flow:check`).
4. A pull request an agent opens while the agents already hold the limit of open pull requests of the repository fails its check; the limit is one fact (`shared/facts/flow.cue`). It binds only what is opened after the check lands on main, so the pull requests already open are never failed by it and their cleanup is never blocked.
5. Unfinished work lands on main switched off: behind a feature flag read through OpenFeature, or behind an abstraction (Branch by Abstraction), never in a stack of pull requests. Flags are declared in CUE and read by OpenFeature's in-memory provider; a flag exists only when a change needs it.
6. Every work record still to be done carries `value`, `time-criticality`, `risk-reduction` and `size`, each one of 1, 2, 3, 5, 8, 13, 20; WSJF is (value + time-criticality + risk-reduction) / size, and the generated index lists each state in WSJF order. The session proposes the numbers; the founder corrects them.

## Consequences

The private monorepo, on Trunk's merge queue, needs the same in its own pull request. The checks of decisions 3 and 4 become required only with the founder's approval of the change of the ruleset. The founder creates the Trunk test collection and its upload key; until then nothing is uploaded.
