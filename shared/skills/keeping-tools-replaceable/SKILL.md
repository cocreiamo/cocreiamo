---
name: keeping-tools-replaceable
description: "Use when a rule, a check or a setting would be written inside the configuration of a tool (Claude Code, git, an editor, an agent runner, a CI service): where it lives, how the tool reaches it, how it is installed."
metadata:
  family: organization
  paths: "hooks/**, adapters/**, lefthook.yml, mise-tasks/setup/**"
---

# Keeping tools replaceable

What the organization decides is written once, for no tool. A tool is an adapter that reaches it, so that changing the tool means writing a new adapter and never rewriting a rule.

## Use this when

- Writing a hook, a refusal, a permission list, an instruction file or any setting that a tool reads.
- Choosing where a check lives, or how a tool is made to run it.
- Adding a tool or an agent runner to the way of working.

## Rules

1. **A rule is written once, in a source that belongs to no tool, and the tool calls it.** The source reads its input in a contract of its own, never a tool's format (`hooks/README.md` is the contract of the hooks: a command on standard input or paths as arguments; exit 0 allows, exit 2 refuses with one line). A tool's file holds the call and nothing of the rule. Example: `hooks/refuse-sleep-loop`, called by `hooks/adapters/claude/pre-bash` and by any other adapter. Not: the same refusal pasted into a file of the user's settings. Source: the founder, 2026-11-30 ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-30-every-tool-is-an-adapter-of-a-neutral-source.md)). Enforcer: the test of the contract (`requirements/hooks-follow-the-neutral-contract.sysml`) for the hooks; the judge's reading for the rest.
2. **An adapter only translates.** It turns the tool's input into the contract and the answer back into what the tool reads, and decides nothing; when a hook fails it refuses, because a check that cannot run has checked nothing. Enforcer: `claudeAdapterOnlyTranslates`.
3. **Setup installs the adapters, from the source, and a check finds the ones that drifted.** `mise run setup` is idempotent and installs what a tool needs where the tool reads it; `mise run setup:check` fails naming what no longer matches. An adapter copied by hand and never checked is a second source. Enforcer: `installedAdaptersMatchTheirSource`.
4. **Adopt before writing.** The manager of the git hooks is a tool from the registry of `mise.toml`, pinned in the lock, that calls the neutral hooks; evaluate the candidates from facts read (licence, how it is pinned, how it calls a command, maintenance) as in `skills/designing/SKILL.md`, rule 3, and state which facts were read. Source: the founder, 2026-11-30. Enforcer: the judge's reading.
5. **A tool's own configuration that has no neutral form yet is named as a gap in the adapter, with the task that removes it.** The adapter of an adopted tool whose rules live in the tool's own format (a rule book of a safety tool) is that tool's adapter, and says so. Enforcer: the judge's reading; not checked.

## Questions to answer before proposing

- If this tool were replaced tomorrow, which lines would be rewritten: only the adapter, or a rule?
- Is the rule in a file that the tool owns, or in a source the tool calls?
- What installs the adapter, and what fails when it is stale?

## Where the result goes

`hooks/` for a check, `adapters/<tool>/` for the call, `lefthook.yml` for git, `mise-tasks/setup/` for the install, with its requirement, test and `_detects_violation` companion; the decision of the founder is in [`decisions/`](https://github.com/cocreiamo/architecture/tree/main/decisions).
