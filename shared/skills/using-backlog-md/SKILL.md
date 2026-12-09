---
name: using-backlog-md
description: "Use when creating, editing or reading a task of a backlog kept with Backlog.md: installing the tool, its non-interactive commands, the task file format, which custom front matter keys and sections its commands keep, and what it must never do (commit)."
metadata:
  family: technology
  paths: "backlog/**, backlog.config.yml"
---

# Using Backlog.md

How the Backlog.md command line behaves when run. Observed on 2026-11-27 with Backlog.md 1.57.4 in a product repository, and compared with the documentation on 2026-12-09 (sources below); the README does not document the commands and flags below, so each rule is observed, and rules 2, 3 and 6 say what the README leaves out. The unit of work, its brief and its report are the repository's own rules.

## Use this when

- Creating, editing, archiving or listing a task.
- Changing `backlog.config.yml` or the layout under `backlog/`.
- Adding a field or a section that every task carries.
- Seeding tasks from a register.

## Rules

1. **Install it from the release binary through mise's `github:` backend, with an exact version and the executable renamed to `backlog`.** Example: `"github:MrLesk/Backlog.md" = { version = "<exact>", rename_exe = "backlog" }`; `mise.lock` records the checksum of each platform's binary. The release assets are one raw binary per platform, and `backlog --version` printed the pinned version. The README names other installs (npm, bun, brew, nix); the release binary is observed, and the release of 2026-11-22 carries one `backlog-bun-<platform>` binary per platform. This repository does not pin the tool in `mise.toml` today.
2. **Initialize non-interactively with explicit flags.** Example: `backlog init <Name> --defaults --integration-mode none --no-git --check-branches false --include-remote false --backlog-dir backlog --config-location root --task-prefix task --auto-open-browser false` wrote `backlog.config.yml` (statuses To Do, In Progress, Done; `auto_commit: false`; `filesystem_only: true`) and the folders under `backlog/`. Not: `--agent-instructions none` together with `--integration-mode none`; the command refuses ("Skipping AI integration cannot be combined with --agent-instructions"). The README documents only `--no-git` (a filesystem-only project, which forces `autoCommit` off) and `--task-prefix`, and says `init` writes a managed block into `AGENTS.md`; the other flags are observed. Not: leaving git integration on; the tool could then commit..
3. **Create a task with `backlog task create`.** Example: `backlog task create "Title" -d "why" -l label1,label2 --ac "<criterion>" --ref <file> --plain` wrote `backlog/tasks/task-<n> - <Title>.md` and printed its path. One `--ac` per acceptance line; a multi-line value needs real newlines. The README shows `-d` and `--ac` on `task edit` and `--dod` on create; `-l`, `--ref` and `--plain` are not in it.
4. **Read a task file as YAML front matter plus Markdown sections.** Keys written by the tool: `id` (`TASK-<n>`), `title`, `status`, `assignee`, `created_date`, `updated_date` (after an edit), `labels`, `dependencies`, `references`, `ordinal`. Sections the tool owns sit between HTML comment markers: Description, Acceptance Criteria (lines `- [ ] #<n> <text>`), Implementation Notes, Final Summary..
5. **Add repository fields as extra front matter keys and extra sections after the tool's own.** Observed on 2026-11-27: two hand-added keys and two hand-added sections survived `backlog task edit` with a status change, an added label, notes, an added criterion and a final summary. Not: editing the text between the tool's own markers by hand; use the command..
6. **Run `backlog doctor` after seeding.** It reports duplicate ids, self-referential dependencies and cycles; it printed none for a probe task. Unverified in the documentation: the README does not mention `doctor`.
7. **Do not commit through the tool.** `auto_commit: false` and `filesystem_only: true` are the configuration as written in the file (the README writes `autoCommit`, set through `backlog config`, and says a filesystem-only project forces it to false); the repository's rule is that an agent never commits..
8. **The default configuration lists three statuses (To Do, In Progress, Done).** `backlog task edit <n> -m <milestone> --ordinal <k>` writes the milestone as its id (`m-<k>`), and `backlog task archive` archives a task..
9. Unverified: concurrent `backlog task create` from two processes (id assignment), the web and board commands (never run), moving a task between worktrees, and the ids after `backlog task delete`..

## Questions to answer before proposing

- Is the new field an extra key or section the tool keeps, and was that tried by running?
- Does the command write only under `backlog/`?
- Is the task addressed by its id?

## Where the result goes

Tasks are files in `backlog/tasks/`; the tool comes from `mise.toml`. Related skills: `using-mise`.

## Sources

- https://raw.githubusercontent.com/MrLesk/Backlog.md/main/README.md: installs, `init --no-git`, task commands, front matter, `autoCommit`, milestones, archive. Read 2026-12-09, Backlog.md version 1.57.4 (not pinned in this repository).
- https://api.github.com/repos/MrLesk/Backlog.md/releases/latest: the latest release and its binaries per platform. Read 2026-12-09, Backlog.md version 1.57.4 (released 2026-11-22).
