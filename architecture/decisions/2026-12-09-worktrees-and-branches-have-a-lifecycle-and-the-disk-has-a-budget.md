---
id: "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"
date: "2026-12-09"
decided: "The disk of the founder (467 GB) filled up. The causes are three: every worktree of the monorepo (about 45 at once, made by the agents under .claude/worktrees/ and by the session under .worktrees/) holds a full checkout with third_party/ (1.7 GB, and growing with every fork imported); the cache of Bazel was 18 GB; and worktrees and branches had no lifecycle (the tidy task removed only branches whose upstream was gone, and the branches of agents have none). The fix is at the root: a new worktree is checked out without third_party/ by a sparse checkout in cone mode, the caches of Bazel are shared and bounded, worktrees and local branches have a lifecycle, and the disk has a budget. All of it is a requirement of shared/ with a test; the requirements are the documentation."
words: "«risolvilo alla radice … riusciamo a fare fine tuning opinionato di bazel etc perché ciò non riaccada? sicuramente c'è il modo giusto di fare ciò in trunk based development. worktree e branch devono avere lifecycle. tutto ciò diventa requisito soddisfatto o meno. i requisiti sono la documentazione», then «si va bene» to seven days as the longest life of a local branch without a pull request and 60 GB as the budget of the disk"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Only a one-off clean-up of the old worktrees: not chosen, the founder asked for the root; the disk would fill again."
  - "Claude Code's own setting worktree.sparsePaths alone: used for the worktrees Claude Code creates, but it lists the folders to include, so it needs every top-level folder named, and it does not reach a worktree made with git worktree add; a git post-checkout hook covers those."
  - "Deleting a worktree with git worktree remove --force: not chosen, a forced removal can lose work; the tidy task removes only a clean worktree whose HEAD is already on the remote."
  - "A shallow or partial clone per worktree: not chosen, the objects are already shared by all worktrees; the cost is the checked out files."
  - "Putting the number of days and the gigabytes in the task only: not chosen, a limit is a declared threshold of the model (running-tests, rule 6)."
applied_in:
  - "shared/tools/src/lib/worktrees.ts and shared/tools/src/bin/worktrees-tool.ts"
  - "mise.toml: git:tidy, disk:check, bazel:clean, third_party:set, post-checkout"
  - ".bazelrc: the shared repository cache and disk cache, with their garbage collection"
  - "shared/requirements: eight requirements of the lifecycle and of the disk"
  - "shared/skills/using-mise/SKILL.md: rules 13 and 14"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09 in the chat, after the disk filled up.

## Decision

1. **A new worktree has no third_party/.** The tracked top-level folders but third_party/ are checked out by `git sparse-checkout set` in cone mode (Git: cone mode is the default and the non-cone mode is deprecated; `set` keeps the pattern in the file of the worktree, so another worktree is not changed). Claude Code's `worktree.sparsePaths` does the same for the worktrees it creates; both lists come from the same function, and the check of the installation fails when a new top-level folder is missing from the committed list. The post-checkout hook does it for the worktrees made by `git worktree add`, once. To work on a fork: `mise run third_party:set <name>`.
2. **The caches of Bazel are shared and bounded.** One repository cache and one disk cache under `~/.cache`, the disk cache with `--experimental_disk_cache_gc_max_size` and `--experimental_disk_cache_gc_max_age` (flags of Bazel 9.3.3, read from its own help).
3. **Worktrees and branches have a lifecycle.** The tidy task removes a worktree and its branch when the remote branch is gone or the pull request is merged or closed, and a local branch with no pull request after 7 days (the copilot's proposal, to be corrected by the founder); only when the worktree is clean and its HEAD is on the remote; never by force. It expunges the output base of Bazel before it removes a worktree and removes the output bases whose workspace is gone. It runs after a merge and at the start of a session.
4. **The disk has a budget of 60 GB** for the linked worktrees and the Bazel caches together (the copilot's proposal, to be corrected by the founder); `mise run disk:check` reports and fails over it.

## Consequences

Each worktree of the main repository holds about a third of what it held. The old worktrees are removed by the first run of the tidy task, one at a time and only when safe.

## Undo

A later decision supersedes this one; the requirements are removed with their tests.

Redone in the typed shape on 2026-12-10 (the tool is TypeScript, tested with vitest). Not carried over: the SessionStart entry and `worktree.sparsePaths` of `.claude/settings.json` (the installation that writes them is now `setup-tool.ts`) and the hook check; `mise run git:tidy` and `mise run disk:check` are run by hand until a later change adds them.

