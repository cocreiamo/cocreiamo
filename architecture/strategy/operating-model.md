# Operating model of agentic work: as-is, to-be, gaps (approved by the founder on 2026-12-03)

Founder's words (kept in the language they were said): «Va benissimo tutto il disegno che hai detto è quello che intendevo … Disegnalo prima e poi migra tutto quanto a questo disegno». Earlier: «l'autonomia deve essere in GitHub Action … localmente si fanno worktree come farebbe qualsiasi sviluppatore … il copilota agisce invece di un utente, mentre il copilota autonomo in GitHub Action ha il coordinamento cognitivo in vece lo sviluppatore … il metodo di lavoro, se lo si standardizza, viene utilizzato anche dal copilota». On cost: «è il prezzo che va benissimo pagare». Lead time is usually about 30 minutes (founder's experience).

## As-is (2026-12-03)

- Client: the founder and one coordinator session on one workstation.
- Executors: subagents spawned inside the coordinator's session on the same workstation; they act with the founder's administrator token; briefs live in a temporary folder outside git; results come back as messages into the coordinator's context; the coordinator writes the judge verdict by hand.
- Agents in GitHub Actions: designed in anima on 2026-12-02 (environments writer, reviewer, coordinator; subscription token installed as an Environment secret), not active; guard tests not written.
- Records: `work/` just introduced (GitHub issues exported and to be deleted); decisions and learnings moving to cocreiamo/architecture.
- Merge gate: GitHub pull request, hosted CI, rulesets (the .github main rule pending apply).
- Approvals by the founder: platform applies, anima releases.

## To-be

### One method, two modes

The agent (team), its skills, roles, `work/` records, pull requests and review are the same in both modes; only who drives changes.

|                   | Copilot (local)                                                             | Autonomous (GitHub Actions)                                                                                         |
| ----------------- | --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| who coordinates   | the developer (product management: the founder with the copilot)            | deterministic workflows (no coordinator agent)                                                                      |
| acts on behalf of | the developer, as a tool                                                    | itself, as a team member                                                                                            |
| identity          | the developer's; commits declare help with `Assisted-By: <agent> (<model>)` | its own GitHub App identity (author or reviewer), least privilege; trailer `Authored-By: <agent> / <run> (<model>)` |
| where             | git worktrees on the developer's machine                                    | ephemeral Actions jobs                                                                                              |
| when              | GPU, local resources, unusual work, the founder's decisions                 | all normal work                                                                                                     |
| accountable       | the developer                                                               | always a human (RACI); the agent acts alone within its autonomy level                                               |

- The founder's session is a copilot (helps decide, writes work items and decisions). Coordination is product management itself, that is the founder with the copilot («coordinatore è il product management stesso / noi con copilota»); there is no coordinator agent. The autonomous side is deterministic workflows.
- Event-driven, no daemons, no polling: an `open` work item lands on main → a deterministic dispatch workflow starts an author job; a pull request opens → a reviewer job (a different agent) writes the verdict; green verdict → merge queue.
- Mutual exclusion: Actions `concurrency: work-<record>`; the claim branch `work/<record>` stays as visible proof; one dispatch run at a time (`concurrency: dispatch`); state is only in files.
- Job timeout 60–90 minutes (2–3× the usual 30-minute lead time); a failed job writes it in the record.
- Hand-off through records: when the autonomous agent needs local work or a decision it opens a work item or decision request assigned to the developer; the copilot takes it with the same method.
- No hosts register, no per-host keys, no dispatcher daemon: capacity is Actions concurrency.
- Identities: the copilot uses the developer's; the autonomous never does. The autonomous identities are two, author and reviewer, plus the OpenClaw App (the founder's assistant).
- Roles are two, author and reviewer. Spike and adopter are fields of the work item (`outcome: record`; `target: <consumer repository>`), not roles.

### Teams, backlog and skills (founder, 2026-12-03, afternoon)

- Teams: product, platform, founder. Enabling is an activity of the platform. `.github` and infrastructure belong to the platform; architecture belongs to the founder, who manages it with the copilot («ma architecture lo devo poter gestire con copilota»).
- One backlog format, `work/`, everywhere.
- Requirements: one file per requirement, everywhere; stakeholder requirements (the 29148 level) live in architecture.
- Skills: duplicates are merged; every technology skill lives in the one shared library (`.github`), product design skills stay in the product; skills have no size budget, the always-loaded context only an alert.
- Conformance to standards: no skill per standard; compliance profiles in `compliance/` (format in `compliance/README.md`), one standard at a time: ISO/IEC/IEEE 12207:2026, then 29148, then ISO/IEC 42001.
- Order of repositories: `.github`, architecture, infrastructure, the sites family, anima last.
- Decisions: [`simplification-of-the-agent-system`](../decisions/2026-12-03-simplification-of-the-agent-system.md), [`teams-are-product-platform-founder`](../decisions/2026-12-03-teams-are-product-platform-founder.md), [`autonomy-levels-by-risk-class-replace-standing-autonomies`](../decisions/2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies.md), [`skills-have-no-size-budget-the-system-prompt-has-an-alert`](../decisions/2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert.md), [`one-file-per-requirement`](../decisions/2026-12-03-one-file-per-requirement.md), [`conformance-lives-in-compliance-profiles`](../decisions/2026-12-03-conformance-lives-in-compliance-profiles.md).

### Injection: upstream, shift left, shield right

- Upstream: input only from reviewed content on main (never comments, issues, forks, `pull_request_target`); least privilege per role (author: push own branch, open PR; no merge, `workflows: none`, no rulesets; reviewer: read-only, never executes PR code); subscription token only in the step that runs the agent; egress closed by default (model API, GitHub, package registries only); tool output is data, never instructions.
- Shift left: guard tests as shared fitness functions (static workflow analysis such as actionlint and zizmor: `${{ github.event.* }}` in `run:`, `pull_request_target`, broad permissions), required; agent configuration (agent workflows, skills, settings, hooks) is a one-way door approved by the founder, never by an agent; an attack-case suite (malicious work item, dependency with hidden instructions) runs on every agent configuration change.
- Shield right: egress firewall in the job (block and log); kill switch (repository variable); per-job limits (timeout, max turns); the judge rejects a change outside the record's `touches`; secret scanning and push protection; job transcript kept as an artifact; nightly attack test with requester credentials; token rotation; an incident record for every anomaly.

### Autonomy levels by risk class (promotion by numbers)

- documentation: autonomous merges alone;
- code with tests: alone, with the judge;
- platform: judge plus the founder's apply approval;
- one-way doors, agent configuration, releases: always the founder.
  A class moves up only on measured results.

### Measure to promote

End-of-task records produce metrics generated from files (no database): lead time, rework, rejected verdicts, defects escaped after merge, token cost per work item.

### Scope and self-modification

- `touches` becomes binding: the judge rejects out-of-scope changes; the dispatch workflow never runs two work items with overlapping `touches` in parallel.
- An autonomous agent never changes the mechanism that governs it; it opens a work item for the founder.

### Kinds of management and their records

The anchors are clause numbers of standards read in the organization's private library (ISO/IEC/IEEE 12207:2026, 29148:2018, 16326:2019, ISO/IEC 20000-1:2018, ISO 90003:2018 reproducing ISO 9001 10.2, ISO 31000:2018, ISO/IEC 42001:2023, IT4IT 3.0.1, Scrum Guide 2020, SAFe 6.0); no text of them is copied here.

| management               | anchor                                                 | records                                                                                                          | where                                                                      |
| ------------------------ | ------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| management               | anchor                                                 | records                                                                                                          | where                                                                      |
| strategy and portfolio   | 12207 6.2.3; IT4IT Evaluate                            | strategic objective and theme; epic (portfolio backlog item) with scope agreement and budget                     | architecture `strategy/`, `portfolio/`                                     |
| product                  | IT4IT Explore; Scrum Guide; 29148                      | product goal; feature (product backlog item); requirements by level (BRS, StRS, SyRS, SRS); roadmap and releases | product repository: product backlog and the SysML model                    |
| delivery                 | 12207 6.3.1–6.3.2 and 6.4; IT4IT Integrate             | work item (task); defect; test; build                                                                            | `work/` of the owning repository                                           |
| service                  | 20000-1 8.5–8.6; IT4IT Deploy, Operate                 | incident; problem; known error; change; service request; release                                                 | `work/` of the platform or product                                         |
| architecture governance  | 12207 6.3.3; TOGAF; 42010                              | decision; policy; architecture roadmap item                                                                      | architecture `decisions/`                                                  |
| risk                     | ISO 31000 6.4–6.7; 42001 6.1.4                         | risk with an owner and a treatment plan; AI impact assessment                                                    | architecture `risks/` and repositories                                     |
| improvement              | ISO 9001 10.2 (via 90003); 20000-1 10                  | nonconformity; corrective action with an effectiveness review                                                    | architecture `learnings/`, `postmortems/`                                  |
| coordination and command | 16326 6.3.1.2 b) and 7.10.6.3; 42001 5.3, A.3.2, A.3.3 | roles and authorities; communication plan (what, to whom, how, how often, escalation); channel to raise concerns | .github (roles, decision-rights matrix); architecture (communication plan) |

- No ISO standard defines epic, feature or story. Epic = portfolio (investment); feature = a WBS element / product backlog item (12207 6.3.1 note 5); task = work item. Requirements are levels (29148 clause 5), not backlog items: a work item satisfies a requirement.
- Link chain: epic → feature → work item; a work item also links the requirement it satisfies (`parent`, `satisfies`, `depends-on`, `blocks`).

### Ticket fields and orchestration (approved)

- Single format in `work/`: migrate anima's backlog (TASK-NNN) and infrastructure's gaps.toml.
- Fields: stable id (e.g. ANIMA-123), states with allowed transitions and who may make them, resolution (done, won't do, duplicate), priority and severity, parent / depends-on / blocks / satisfies, acceptance criteria, dates (opened, started, finished, due), target release, watchers; commits and pull requests carry the trailer `Work: <id>`.
- Single truth: main on the remote, ordered by the merge queue; a local copy is a draft.
- Fast lane: a pull request touching only `work/` and respecting allowed transitions merges by itself in seconds.
- Stop: jobs run in `concurrency: work-<id>` with `cancel-in-progress: true`; a change of the record on main re-runs the dispatch workflow, which stops (paused, cancelled) or restarts (scope changed) the job.
- Delivery bound to the record version: the pull request carries `Work: <id>@<record sha>`; the judge rejects a delivery built on a stale record.

### People, command and communication (approved)

- Chain of command: product management, the founder with the copilot, sets priorities across teams and takes escalations; there is no coordinator agent. Work between teams goes peer to peer through records in the owner's repository (mission command: command and escalation centralized, execution decentralized).
- Decision-rights matrix per area (who decides, who is consulted, escalation to the founder as final authority).
- People are `assignee` like agents: two or more developers work without changes; each developer's copilot acts with that developer's identity and takes work assigned to that developer, with the same claim branch.
- Stateless channel: one organization router (Actions on events on main) routes each event by rules kept in git: (1) accountability from the decision-rights matrix (action needed: approvals, decision requests); (2) assignment; (3) watchers and subscriptions by area; (4) on-duty rotation for incidents; (5) severity → interrupt, daily digest, or pull (generated index). Each person's preferences (channel, quiet hours, digest frequency) and channel addresses are personal data and live in a secret store, never in git; git names roles, not people. Replies come back through OpenClaw, which reads the Telegram bot's updates by long polling and turns them into a signed record change (see the interface server).
- A personal assistant (OpenClaw-like) is optional and per person, a client of the router: it may summarize and reply for its person, never route for the organization, never with more power than its person.
- Improvement records carry an effectiveness review (ISO 9001 10.2); risks carry an owner and a treatment plan (ISO 31000).

### Clarifications (founder, 2026-12-03)

- The founder is code owner of the governance paths («io devo essere il code owner di me stesso, anche solamente per mettere il giusto imprinting»): CODEOWNERS in .github and architecture name the founder for principles, decisions, agent configuration (workflows of agents, skills, settings, hooks) and the decision-rights matrix; this is also the self-modification gate.
- The router is deterministic: the five rules are data (matrix, assignee, watchers, rotation, severity); no model decides who receives. A model may only write the text of a digest. Replies use fixed choices (buttons such as Approve / Reject / Ask), so turning a reply into a record change is deterministic too.
- This is not a distributed OpenClaw: the router is a stateless workflow with no conversation memory and no agent; the state is the records. Day one: outbound notifications only, sent from Actions directly through the Telegram bot API with buttons (or e-mail), never through OpenClaw; buttons and the reply endpoint come next; a personal assistant is not built. A conversational channel with the copilot (the founder's coordinator session) is the copilot's client, not the organization router.
- GitHub and governance are the walking skeletons: these gaps are built there first.

### The interface server and OpenClaw

Founder, 2026-12-03: «Installeremo OpenClaw su un server e useremo quello come interfaccia … Ci serve un host, una macchina sempre accesa nostra … GitHub Action deve essere la chiave per l'esecuzione stateless»; «Sì, a tutto il disegno»

Founder, 2026-12-03, on the boundary of the assistant: «vorrei che tools-deny no … la sicurezza non deve essere a edge secondo me … è un MIO ASSISTENTE»; «non dobbiamo rendere ht-bare bullet proof»; then «si» to the design below.

| place                              | duty                                                                                                                                     | state                                     | may be off |
| ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------- | ---------- |
| place                              | duty                                                                                                                                     | state                                     | may be off |
| interface server (ours, always on) | OpenClaw: the founder's interface (Telegram first); reads the bot's replies and button presses and turns them into records or dispatches | cache only: what matters becomes a record | no         |
| git remote (main)                  | the only truth                                                                                                                           | everything                                | —          |
| GitHub Actions                     | all execution, stateless: dispatch workflows, authors, reviewers, notification router                                                    | none                                      | ephemeral  |
| local workstation                  | the developer's copilot in worktrees                                                                                                     | none                                      | yes        |

- Loop: an event on main concerning the founder → deterministic router in Actions → message with buttons sent directly through the Telegram bot API (no model, no inbound port) → reply → OpenClaw, reading the bot's updates by long polling, writes the record change through the `work/` fast lane and sends `repository_dispatch` → the dispatch workflow in Actions runs what is needed → outcome back through the router. The workstation may be off.
- OpenClaw is the founder's assistant, never a coordinator: it speaks with and for the founder; what runs in Actions is decided by the deterministic dispatch workflow.
- The boundary is the identity with which the assistant touches the organization, not the machine. Toward GitHub OpenClaw uses only its own minimal App (write `work/` records through branches and pull requests, send `repository_dispatch`). The assistant's host never holds organization credentials with administrator power: no `gh` authenticated with the founder's account or any founder token able to review, approve, merge, administer or apply, and no cloud or Cloudflare keys. This is the only hard rule: with the founder's token there, the assistant could approve pull requests, bypass administrator protections and run applies without the founder's second factor. A read-only token (contents, pull requests, actions, metadata: read) is allowed.
- One-way doors (releases, applies, agent configuration) are approved inside GitHub by the founder (the notification carries the direct link; GitHub mobile, with the founder's second factor); a compromised OpenClaw cannot release anything. Everything else may be approved from the chat.
- Protections live with the resource owner (GitHub and the platform), not with the requester: rulesets on main (pull request, required checks, merge queue); CODEOWNERS (governance and agent configuration approved by the founder); one-way doors approved by the founder inside GitHub with the founder's second factor; organization secrets only in Actions Environments. If the assistant errs or is manipulated, at most it writes a work item or starts a job; everything else goes through the gates (principle: security control lives with the owner).
- What the assistant does on the founder's behalf stays traceable: the records and commits it writes carry `Assisted-By: openclaw (<model>)` and say "on behalf of the founder", so they are distinct from what the founder wrote. Its memory is a cache; what matters becomes a record in git.
- The assistant's brain is Claude Code on the founder's subscription: it shares the quota with the founder's other work.
- Service requirement (not security): the assistant must always be available, so the gateway runs as a service and its runtime is kept at the version the project supports. The host is the founder's own machine: its configuration (tools, user, disk, network) is the founder's choice and not a requirement of the design.
- Notifications do not go through OpenClaw: its `/hooks/agent` endpoint runs a model turn (cost, untrusted input, a reachable endpoint). OpenClaw hooks stay disabled and no inbound tunnel is needed. Source: https://docs.openclaw.ai/automation/cron-jobs/webhooks
- Telegram first, no WhatsApp for now: OpenClaw reaches WhatsApp through Baileys (unofficial WhatsApp Web), with account-ban risk and session credentials on disk. Sources: https://docs.openclaw.ai/channels/whatsapp, https://docs.openclaw.ai/channels/telegram
- No ClawHub skills: only our own tool, because malicious skills were reported in early 2026 (secondary press). Our tool (gap 22) is a small MCP server with two functions, write a `work/` record change through a branch and pull request and send `repository_dispatch`, holding the OpenClaw App key.
- Trust model of the project: one trusted operator per gateway, not a multi-tenant boundary; this matches the founder's personal interface. Source: https://github.com/openclaw/openclaw
- Removed from the earlier recipe: tool denial (`tools.deny`), a dedicated user, disk encryption, SSH only on the tailnet, egress limits and the sandbox requirement; they are the founder's choices on the founder's machine.
- Updates: releases come several times a week and 73 security advisories exist (latest high on 2026-11-19): pinned version, a deliberate weekly update after reading the advisories, `openclaw security audit --deep` after each update, no automatic update. Sources: https://docs.openclaw.ai/install/updating, https://github.com/openclaw/openclaw/security/advisories
- Removed: the Claude Code Telegram plugin (not adopted), a separate reply endpoint, any execution on the workstation.
- New gaps: 21. assistant service always available (gateway as a service, supported runtime) (founder); 22. the assistant's minimal identity (App: work/ records, repository_dispatch); 23. router in Actions delivering to OpenClaw; 24. approval links for one-way doors in notifications.

## Shape at scale: 600 pull requests a day, one person

Founder, 2026-12-03, late afternoon: «pensa come sarebbe un'organizzazione compliant iso, con volume 600 pr al giorno da UNA SOLA PERSONA. dalla scala partiamo a ritroso per capire la forma delle scelte senza snaturare compliance capendo quali sono i gateway di protezione tipo main-green». Approved in chat, part by part («ok»). Record: [`the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day`](../decisions/2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day.md).

**Target.** One person, about 600 pull requests a day, compliant with the ISO standards the organization follows. The sections above are read against it: where they ask a person per change, they change.

**Principles.**

1. Merge never waits for a person: it happens when the automatic gates are green.
2. Human friction only where harm is irreversible; elsewhere it is waste.
3. The founder supervises the system, not the changes: states what to do, decides one-way doors, reads metrics, corrects rules.

The standards require a defined process, verification evidence, independent review proportionate to risk, records and traceability, an accountable person and a periodic management review. They do not require a person per change. The exact clauses are fixed in the 12207 profile ([`work/2026-12-03-compliance-profile-12207-2026.md`](../work/2026-12-03-compliance-profile-12207-2026.md)); none is cited here.

**Five gates.**

| Gate                  | What                                                                                                                              | Who                                                           | Founder per day |
| --------------------- | --------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------- | --------------- |
| 1. Main green         | Required checks in the merge queue: tests, guard tests, requirements trace, signatures, secret scan, licences                     | machine, always                                               | 0               |
| 2. Independent review | Verdict by another identity (the reviewer App); the judge rejects changes outside `touches`                                       | machine, always                                               | 0               |
| 3. Risk class         | One-way doors: agent configuration and self-modification, security controls, release, apply, licences, strategy. Only those paths | the founder, with the second factor                           | a few           |
| 4. After merge        | Main red: automatic revert; promotion before release; kill switch                                                                 | machine                                                       | 0               |
| 5. System supervision | A sample of pull requests re-read; metrics from the records (reverts, escaped defects); monthly review; learnings become rules    | the founder; it never blocks; daily digest and monthly review | digest          |

Gate 3, reinforced: a one-way door closes only through an act that passes the founder's second factor in GitHub's interface, which a token alone cannot do. Reason: the copilot runs with the founder's identity and token, so it has the same powers, and API calls do not ask for the second factor. What GitHub offers for this, and where it falls short, is in [`work/2026-12-03-gate-3-second-factor-research.md`](../work/2026-12-03-gate-3-second-factor-research.md).

**Consequences of the scale.** Checks run in under 10 to 15 minutes; flaky tests are the main enemy (a flaky check is fixed or removed, never retried by hand); the merge queue batches. The comparison of the open pull requests and of the rulesets against these gates is in [`work/2026-12-03-shape-at-scale-comparison.md`](../work/2026-12-03-shape-at-scale-comparison.md).

## Weaknesses (accepted, with mitigation)

| Weakness                                                                      | Mitigation                                                                                    |
| ----------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| single vendor for autonomy; shared quota between autonomous and copilot       | per-job budget; neutral source allows a second adapter (API key) later                        |
| subscription terms in CI read by the founder, not verified by the coordinator | re-read the terms before switching on (Unverified)                                            |
| judge and author on the same model: correlated errors                         | automatic checks first; different roles and prompts; the founder samples 1 in N pull requests |
| cross-repository work                                                         | App installed per repository; the work item goes to the owner; no cross writes                |
| the copilot holds the developer's powers; local injection possible            | local deny lists and hooks; no administrator action without asking                            |
| the founder is the bottleneck for applies, releases, one-way doors            | acceptable now; autonomy levels reduce it                                                     |
| no observability of cost and quality                                          | metrics from task records                                                                     |
| stateless dispatch workflow in Actions                                        | `concurrency: dispatch`; state in files                                                       |

## Gaps and their work items

After the simplification of 2026-12-03 the owner `enabling` reads `platform`; the work items carry the change in their Log. Each gap is a work item in `work/`, state `open`, in this order (priority = the number).

1. [Guard tests and static workflow analysis as shared required checks (.github), before anything is switched on](../work/2026-12-03-operating-model-01-guard-tests-and-static-workflow-analysis-as.md) (owner: platform)
2. [Autonomous identity: two GitHub Apps, author and reviewer, plus the OpenClaw App, with least privilege, installed per repository (platform); the founder installs credentials](../work/2026-12-03-operating-model-02-autonomous-identity-a-github-app-per-role.md) (owner: platform)
3. [Shared reusable workflows for dispatch, author, reviewer in .github, from anima's design (event-driven, concurrency, timeout, kill switch, egress firewall, transcript artifact)](../work/2026-12-03-operating-model-03-shared-reusable-workflows-for-coordinator-writer-reviewer.md) (owner: platform)
4. [`touches` binding: judge check and dispatch rule](../work/2026-12-03-operating-model-04-touches-binding-judge-check-and-coordinator-rule.md) (owner: platform)
5. [Autonomy levels by risk class in `.github` (standard + check of which classes may merge alone)](../work/2026-12-03-operating-model-05-autonomy-levels-by-risk-class-in-github.md) (owner: platform)
6. [Metrics generated from end-of-task records](../work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md) (owner: platform)
7. [Self-modification gate (agent configuration paths require the founder)](../work/2026-12-03-operating-model-07-self-modification-gate.md) (owner: platform)
8. [Attack-case suite for agent configuration changes](../work/2026-12-03-operating-model-08-attack-case-suite-for-agent-configuration-changes.md) (owner: platform)
9. [Replace the hosts register and `working-across-hosts` with `working-modes` (copilot and autonomous, hand-off)](../work/2026-12-03-operating-model-09-replace-the-hosts-register-and-working-across.md) (owner: platform)
10. [The founder's session is the copilot (product management): briefs are work items in git, not temporary files](../work/2026-12-03-operating-model-10-the-coordinator-session-becomes-a-copilot-briefs.md) (owner: founder with the copilot)
11. [Consumer alignment: every repository adopts `work/`, the generator, the shared workflows; AGENTS.md of consumers say "a work item in infrastructure/work/" instead of "an issue"](../work/2026-12-03-operating-model-11-consumer-alignment-every-repository-adopts-work-the.md) (owner: platform)
12. [Delete GitHub issues after export and switch issues off (platform)](../work/2026-12-03-operating-model-12-delete-github-issues-after-export-and-switch.md) (owner: platform)
13. [Ticket fields, state machine and transition rights in the `work/` format; `Work:` trailer](../work/2026-12-03-operating-model-13-ticket-fields-state-machine-and-transition-rights.md) (owner: platform)
14. [Migrate anima backlog and infrastructure gaps.toml to `work/`](../work/2026-12-03-operating-model-14-migrate-anima-backlog-and-infrastructure-gaps-toml.md) (owner: platform)
15. [Fast lane for `work/`-only pull requests](../work/2026-12-03-operating-model-15-fast-lane-for-work-only-pull-requests.md) (owner: platform)
16. [Event orchestration: cancel-in-progress per record; record-version binding; judge rejects stale deliveries](../work/2026-12-03-operating-model-16-event-orchestration-cancel-in-progress-per-record.md) (owner: platform)
17. [Decision-rights matrix and communication plan](../work/2026-12-03-operating-model-17-decision-rights-matrix-and-communication-plan.md) (owner: founder)
18. [Organization router: routing rules in git, people and channels in the secret store, reply endpoint (the reply path is OpenClaw's, not a separate endpoint: see the interface server)](../work/2026-12-03-operating-model-18-organization-router-routing-rules-in-git-people.md) (owner: platform)
19. [Portfolio folder in architecture (epics with scope agreement) and the feature level in each product backlog; link checks (every product work item has a parent; every epic links a strategic theme)](../work/2026-12-03-operating-model-19-portfolio-folder-in-architecture-and-the-feature.md) (owner: platform)
20. [Effectiveness review in learnings; owner and treatment plan in risks; `risks/` and `postmortems/` in architecture](../work/2026-12-03-operating-model-20-effectiveness-review-in-learnings-owner-and-treatment.md) (owner: platform)
21. [Assistant service always available (gateway as a service, supported runtime)](../work/2026-12-03-operating-model-21-interface-server-as-code-with-openclaw-installed.md) (owner: founder)
22. [OpenClaw's minimal identity (a GitHub App: write `work/` records, send `repository_dispatch`)](../work/2026-12-03-operating-model-22-openclaw-s-minimal-identity.md) (owner: platform)
23. [Router in Actions delivering to OpenClaw](../work/2026-12-03-operating-model-23-router-in-actions-delivering-to-openclaw.md) (owner: platform)
24. [Approval links for one-way doors in notifications](../work/2026-12-03-operating-model-24-approval-links-for-one-way-doors-in.md) (owner: platform)
