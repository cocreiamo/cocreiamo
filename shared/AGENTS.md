# Shared repository of the organization: instructions for AI agents

This is `shared/`, the folder of the cocreiamo monorepo that every agent reads: the part of the architecture that every agent reads (the layout is in `README.md`, the terms in `GLOSSARY.md`), and the shared mechanism that carries it out. What is read to decide and to remember (decisions, learnings, strategy, capabilities, products, compliance reviews) is in [`architecture/`](../architecture); a file is here only if an agent working in another folder needs it. It holds what the organization shares: the community health files GitHub applies to every repository without its own, the reusable workflows, the shared Renovate preset and the skills of the organization, which include the technology skills.

## Start here

Work starts from the rules below and the skills of the organization, loaded by the paths you touch. A skill is know-how for a task; a principle that always applies is a line below with its document in `principles/`. Skills that have not yet moved here are still those of the product folder `anima/`, named in its `AGENTS.md`; follow the decisions they record rather than reopening them.

The core of the engineering standards, loaded by every agent, is `agents/core.md`. How a standard is written is `skills/writing-standards/SKILL.md`; what is learned is recorded as in `skills/learning-cycle/SKILL.md`, in [`learnings/` of `architecture/`](../architecture/learnings); the review at each promotion is `skills/reviewing-standards/SKILL.md`. Agents are composed as in `skills/composing-agents/SKILL.md` (roles in `roles/`, environment profiles in `environments/`); the founder's decisions are recorded as in `skills/recording-decisions/SKILL.md`, in [`decisions/` of `architecture/`](../architecture/decisions).

Technology skills are shared, named `using-<tool>` and loaded by the paths they list, even when one product uses the tool: mise (`using-mise`), SysML v2 (`using-sysml-pilot`), decision records (`using-adrs`), Backlog.md (`using-backlog-md`), podman (`using-podman`, `using-quadlet`, `using-bootc`, `using-testcontainers-podman`), OpenTofu (`using-opentofu-terragrunt`), Google Cloud (`using-google-cloud`), GitHub (`using-github-actions`, `using-github-repositories`, `using-github-merge-queue`, `using-github-job-tokens`, `using-github-apps`), Renovate (`using-renovate`), StepSecurity Harden-Runner (`using-harden-runner`), the scanners gitleaks, trivy and tflint (`using-security-scanners`), Keycloak (`using-keycloak`), OpenBao (`using-openbao`), PostgreSQL token logins (`using-postgresql-oauth`), and the Cloudflare skills. A technology skill holds what is true of the tool for anyone, each rule with its source; how a product designs its own parts stays in the product repository.

## Rules

- The founder leads as architect: propose one recommendation, get the decision, then write it. Nothing here is written speculatively.
- A requirement is written in SysML v2 under `requirements/` and never names a product. The requirements of a product or of the platform refine and satisfy these from their own repository.
- A decision taken by the founder is quoted in their words, with its date.
- Repository text is English. The repository is public, and strategy, plans, decisions and architecture belong in it; only what stops working if known stays out (`principles/secret-if-it-fails-when-known.md`): no credential, no real name of a subtenant (a customer of a brand), no name or address of a person.
- When a check blocks an action, do not work around it; report it.
- Design by the four orders: state the problem first, separate known from assumed, choose what is cheapest to reverse, bound every resource, fail loudly, one fact one home; then the consequences, the structure, and the rules about rules (`principles/designing.md`).
- A refusal is a fact about the environment: stop that step, carry on with the independent work, never reach the denied effect by another route, never run for another agent what it was denied (`principles/handling-denials.md`).
- A report starts with which tasks of the backlog moved and how many remain, and is written for a reader who was not there (`principles/reporting-to-the-leader.md`).
- Content, ledger and logs are three flows that never overlap: the tenant store holds the content, an immutable ledger only metadata, logs only infrastructure debugging with the W3C trace id and no user text (`principles/content-ledger-and-logs-are-three-flows.md`).
- One method, two modes: the assistant on the developer's machine and the autonomous agent in GitHub Actions; hand-off goes through a record and the two identities never mix (`principles/working-modes.md`).
- A new rule lives where its kind says: an enforceable rule is a check, a hook or a generator first; an always-true principle is one line here; only know-how for a task is a skill (`skills/writing-standards/SKILL.md`, rule 22).

- Commits follow Conventional Commits and are signed; a commit made with AI assistance keeps the `Co-Authored-By` trailer naming the assistant. Every record and commit names its author as in `memory/README.md`.
- Every change reaches `main` through a pull request.
- Every version is exact and every action is pinned by its full commit SHA, with the version in a comment. Tools come from `mise.toml`.
- `mise run check` and `mise run format` are the entry points, locally and in CI.
- Never write a person's name or e-mail address; two exceptions: the legal name of the copyright holder in licence texts, and the legal name of the controller in the legal pages of the site, which the law requires.
- Never change a repository or organization setting without the founder's explicit approval.
- A reusable workflow or a preset is used by other repositories and folders: a change to it changes them. Callers pin a commit.
- Every name belongs to a class declared in `standards/naming.toml`, with one formula (`skills/naming/SKILL.md`); `mise run naming:check` checks the organization's, and a folder calls it from `shared/`.
- Name the role with the standard vocabulary, keep the domain in its fence, let the machine check the shape and people check the meaning (`skills/naming/SKILL.md`; the shape by `mise run naming:check`, the meaning in review).
- A comment says only what the code cannot say; documentation goes to its home (`skills/writing-comments/SKILL.md`); `mise run comments:check` checks the organization's, and a folder calls it from `shared/`.
- A rule, a check or a setting is never written inside the configuration of a tool: it lives in a source that belongs to no tool (`hooks/`), the tool calls it through a thin adapter, and `mise run setup` installs the adapters (`principles/keeping-tools-replaceable.md`).
- A skill is a directory `skills/<name>/SKILL.md` in the Agent Skills open format; the files of the agent tool in `.claude/skills/`, `.claude/rules/` and `.claude/agents/` and `CLAUDE.md` are generated by `mise run generate` and never edited by hand (`skills/composing-agents/SKILL.md`, rule 11).
- How a repository of the organization states requirements, verifications, thresholds and markers is specified in `requirements/requirements-model.md`; every model follows it.
- Requirements are written by the method of `skills/specifying-requirements/SKILL.md`: concerns, use cases, requirements with method and assumptions, the what-happens-if review, the founder's yes; `mise run requirements:check-set` checks the set.
- New code of a check, a task or a workflow follows `skills/closing-boundaries-by-design/SKILL.md`: logic in TypeScript (strict) on `shared/core`, configuration and wiring in CUE, the rest generated from one typed source; a check is declared with `fitness(<RequirementName>, ...)`, which writes its test and its `_detects_violation` companion. The Python and shell that exist stay until a lane replaces them (`MIGRATION.md`).
- Every check of `shared/` is a requirement, a file of its own in `requirements/` with its source (`requirements/requirements-model.md`), with a test named like its verification (`tests/`) and a `_detects_violation` companion. `mise run check` validates the model and runs the tests. To add a check, add the requirement file (with its `@Source`), its verification, both tests and its line in `CHECKS` of `tests/test_model.py`; `mise run requirements:trace` checks the trace.
