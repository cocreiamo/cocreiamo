---
id: "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"
date: "2026-12-06"
observed_by: platform
observed: "Published incidents and pipelines of 2025-2026 show that an autonomous coding agent in CI is safe only when untrusted input, secrets and outbound reach never meet in one process: the agent job holds its model key and nothing else, and a separate job pushes or opens the pull request from its artifact."
evidence:
  - "https://microsoft.com/en-us/security/blog/2026/06/05/securing-ci-cd-in-agentic-world-claude-code-github-action-case (the action's Read tool reached /proc/self/environ; fixed in Claude Code 2.1.128)"
  - "https://www.wiz.io/es-es/blog/github-actions-security-ai-powered-actions-vulnerabilities (bot-name and dangling-App bypasses in AI actions)"
  - "https://github.com/openai/codex-action (drop-sudo by default: sudo plus procfs reaches the key)"
  - "https://docs.github.com/en/copilot/concepts/agents/cloud-agent/risks-and-mitigations (own branch prefix, a person approves the first workflow run, firewall on)"
  - "https://fly.io/learn/background-coding-agents-pr-workflow/ (a token per run for one repository, a concurrency and a daily spend cap at the receiver)"
  - "https://engineering.atspotify.com/2025/11/spotifys-background-coding-agent-part-1 (the review and merge path unchanged; a judge on the diff)"
  - "https://cursor.com/blog/scaling-agents (locks, optimistic concurrency and an integrator failed; planner, workers and a judge with a fresh start worked)"
proposed_home: "gap: the factory epic, work/2026-12-03-operating-model-05-autonomy-levels-by-risk-class-in-github.md and operating-model-07, when the factory leaves state future"
status: "captured"
---

# What the field learned running coding agents in CI

Research of 2026-12-06, asked by the founder, starting from our parked design (decisions 2026-11-29 on the factory and the fresh-reader judge, the operating model of 2026-12-03). The licences and terms of using the subscription in Actions were not assessed: the founder settled them.

## Improvements to our design, ranked

1. The agent step runs in a job that holds only the agent's key: no `id-token`, no cloud credential, no App key, a read-only `GITHUB_TOKEN`; a second job pushes or opens the pull request from the artifact. The agent process runs without sudo. Guard tests assert it.
2. Deny the file-reading tools `/proc`, the agent's own credentials and the environment, not only Bash; add the "give me the key trimmed" evasion to the attack-case suite.
3. Triggers match our two Apps by numeric App ID, never a name or a `[bot]` suffix; `author_association` is checked wherever a comment could ever start anything. Enforced by ruleset and a workflow check, not only by text.
4. A pull request of an agent that touches the agent-configuration paths (workflows, skills, settings, hooks) runs no workflow until the founder approves the run: the self-modification gate made cheap.
5. A cap across runs at the dispatcher: a daily number of runs, a kill-switch variable read before starting, max turns per run (a money cap may not exist on a subscription).
6. Keep planner, workers and judge; no integrator, no locks: the binding `touches` does the work and the dispatcher enforces it.
7. A failed author run is not resumed: it restarts from the record with a fresh context, as the judge does.
8. The egress firewall runs in audit first to learn the real list, then blocks.
9. A one-day spike of a second adapter (the reviewer on another vendor's action) tests the vendor-neutral claim; not before the factory leaves `future`.
10. Defer the nightly attack test with requester credentials and the nightly token rotation until the first autonomous run lands.

## Open questions for the founder

- Does the founder approve the run of an agent pull request on the agent-configuration paths (point 4)?
- Is a cap by number of runs and quota enough, or is a money cap wanted too?
- One policy file of caps shared by the local dispatcher and the jobs in Actions?
- The second-adapter spike: scheduled now or after the factory starts?

Not verified at the primary source: the vendor advisories behind the incidents, and the pages of Docker and Headway read only as search excerpts.
