---
id: "2026-12-11-mutation-testing-renovate-and-the-agent-port"
date: "2026-12-11"
decided: "Renovate proposes the updates of the public monorepo from a configuration at its root, in grouped weekly pull requests, with every version and digest kept exact; patch and digest updates merge by themselves through the merge queue when green. Mutation testing (StrykerJS with the Vitest runner) replaces the hand-written failing companion from now on: each measured package has a mutation score floor that may only rise, run on the affected packages for a pull request and in full every night; a companion stays only where mutation cannot reach, listed with its reason. Agents run through one entry point of ours, `mise run agent:run -- <task>`, a versioned task file of shared/ run by Claude Code headless behind one adapter, replaceable by another command-line tool; no claude-code-action. The first task is the advisory review of every pull request whose head is a branch of this repository, posted as one comment."
words: "«si tutto … tranne che mutation anche per compagni fin da subito» «ok per tutto procedi»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the hand-written `_detects_violation` companion as the evidence that a check was seen failing: not chosen, the founder asked that mutation stands for the companions from the start; a companion shows one wrong input, a mutation score shows how much of the code a wrong line would go unseen in."
  - "Mutation testing first beside the companions, the companions removed later: not chosen, the founder's words «tranne che mutation anche per compagni fin da subito»."
  - "anthropics/claude-code-action for the review: not chosen, the founder approved one entry point of ours, the same locally and in CI, with the agent tool behind an adapter."
  - "Renovate's vendor application instead of our scheduled run: not chosen, ADR 0016 keeps the run ours; only the repository configuration changes."
applied_in:
  - "renovate.json: the configuration at the root (moved from .github/renovate.json)"
  - "shared/facts/mutation.cue and generated_shared.cue: the floors and the generated Stryker configuration of each package"
  - "shared/mise.toml: mutation:check-core and mutation:check-tools; shared/tools/src/lib/ratchet.ts, kind stryker"
  - "shared/requirements/mutation-scores-follow-the-floor.sysml, shared/requirements/requirements-model.md (rules 6 and 7)"
  - "mise.toml: agent:run, agent:fetch-diff and agent:post-review; shared/tools/src/lib/agent.ts; shared/agents/tasks/review.md"
  - "shared/requirements/agent-tasks-run-behind-one-adapter.sysml"
  - ".github/pipeline/quality.cue: the workflows Mutation and Agent review"
recorded_by: copilot
---

The words were said in Italian on 2026-12-11, in answer to the copilot's proposal for the quality lane: the first to the whole proposal, with mutation testing standing for the companions from the start; the second to the agent runner (no claude-code-action, one entry point `mise run agent:run -- <task>`, Claude Code headless today and another adapter possible later).

## Decision

1. **Renovate, at the root of the monorepo.** `renovate.json` extends the recommended preset, pins actions by commit and images by digest, pins npm ranges (as the private monorepo does), and runs on Monday mornings: minor and major updates are grouped by ecosystem (mise tools, npm packages, Bazel modules, actions and images, OpenTofu providers); every patch and digest update is one group that merges by itself through the merge queue, three days after its release. A one-way door stays with a person, in a group of its own.
2. **Mutation is the evidence that a test sees its code fail.** Stryker mutates the code of each measured package and its tests must fail on each mutant. The floor of each package is a fact of `shared/facts/mutation.cue`; Stryker fails below it (`thresholds.break`, generated) and the ratchet fails when the score is more than a point above it. A pull request that changes a measured package runs Stryker incrementally from the result the nightly run keeps; the nightly run measures every mutant.
3. **The companion rule changes.** A check is no longer required to have a `_detects_violation` companion: the mutation score of its package stands for it. A companion stays only where mutation does not reach: the tests that read the repository itself (`tests/tree/`), which an instrumented source would change under them, listed with that reason in the test of the pairing.
4. **The agent port.** A task is a Markdown file of `shared/agents/tasks/` with its front matter (description, access). `mise run agent:run -- <task>` reads it and runs it through one adapter; the adapter of today runs Claude Code headless, pinned through mise, with Sonnet, signed in from `CLAUDE_CODE_OAUTH_TOKEN`, with only the tools that read.
5. **The first task, review.** On every pull request whose head is a branch of this repository, never a fork and never `pull_request_target`, a job runs the review task and posts its findings with `gh` as one comment, replaced at each push. It is advisory: not a required check. One run per pull request, cancelled by a new push.

## Consequences

The companions already written stay where they kill mutants; the requirement no longer demands new ones. A low score is visible and can only rise. The review spends the subscription of the token for each push of a pull request; a fork is never reviewed.

## Undo

A later decision supersedes this one: the companion rule is restored in `requirements-model.md` and its test, the mutation workflow and facts are removed, and the review workflow is removed from `generated_ci.cue`.
