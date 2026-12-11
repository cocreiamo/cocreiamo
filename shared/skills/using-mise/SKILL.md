---
name: using-mise
description: "Use when adding or changing a mise task, tool, git hook, lockfile entry, environment variable or dev container setting in any repository: file tasks, the github backend, npm and pipx lock material, parallel tasks sharing files, a user-level configuration leaking in, and the tasks that call a typed command."
metadata:
  family: technology
  paths: "mise.toml, mise.lock, mise-tasks/**, .mise/**, .devcontainer/**"
---

# Using mise

How mise, the single entry point for tools and tasks, behaves when run. The conventions of a repository (which tasks exist, what `check` holds) are its own; this is what is true of the tool for anyone. Facts observed in a product repository from 2026-11-27.

## Use this when

- Adding a tool, a task or a git hook.
- A task passes alone and fails in the task that runs them all.
- A tool installs on one machine and not on another.
- Isolating a run from the user's own mise configuration.

## Rules

1. **Write a task as a file of its own under the folder's `mise-tasks/`, which `task_config.includes` of its `mise.toml` names.** A task `<area>:<verb>` is the table `["<area>:<verb>"]` alone in `mise-tasks/<area>/<verb>.toml`; mise reads every `.toml` file of an included folder as task tables, and the list replaces the default task folders; that it reads the subfolders too and that a task of an included file has the `config_root` and default `dir` of the `mise.toml` that includes it are observed (2026-12-11, mise 2026.11.10), not stated by the page; so two changes that add different tasks never edit the same file (requirement `aRegisterEveryLaneAddsToHoldsOneEntryPerFile`). A script task is an executable file there, with its description in a comment line: `#MISE description="..."`; dependencies with `#MISE depends=["..."]`. Not: a `[tasks.*]` table in `mise.toml`, but for a task that pins `tools` of its own, which Renovate reads only there (`skills/using-renovate/SKILL.md`, rule 5). A typed reader takes the tasks of a folder from `miseTasks` of `shared/core`, never by parsing `mise.toml` alone.
2. **Run tasks under `depends` as if they were parallel.** The page on file tasks does not state whether they run in parallel or in what order (read 2026-12-09), so this is observed, not documented. Not: expecting them in sequence; anything they share on disk must be safe for that, and two model exports once overwrote each other. Write into a directory of its own, then move it into place in one step..
3. **Generate git hooks with `mise generate git-pre-commit --write --hook <hook> --task <task>`.** The message file is passed to the task of a `commit-msg` hook..
4. **Install a tool absent from the registry through the `github:` backend with an exact version.** Example: `"github:<owner>/<repo>" = "<exact version>"`; a release binary needing another command name takes `{ version = "<exact>", rename_exe = "<name>" }`..
5. **Expect `npm:` and `pipx:` tools to write lock material under `.mise/locks/` as well as `mise.lock`.** `lockfile = true` under `[settings]` records URLs and checksums per platform in `mise.lock`; generated lock files are never edited by hand..
6. **Keep caches and data inside the project with `{{config_root}}` in `[env]`.** Example: the cache of a tool under `.cache/`. Not: a tool that writes beside the source or into the home of the person; a repository that still has Python runs it only through `mise` and sets `PYTHONPYCACHEPREFIX` and `UV_PROJECT_ENVIRONMENT` under `.cache/` until its last script is replaced (`skills/closing-boundaries-by-design/SKILL.md`, rule 4).
7. **A task is wiring: it calls one typed command.** Example: `run = "node shared/core/src/bin/generate.ts write --root ."`; Node runs TypeScript files as they are, and its version is the one pinned in `[tools]`. Not: a shell loop, a pipeline that parses another tool's text or logic in the `run` string; it becomes a command with a test. While a repository still has Python, `UV_PYTHON_PREFERENCE = "only-system"` in `[env]` makes `uv` use the pinned one.
8. **Isolate a run by pointing mise's data, cache, state and trusted paths inside the project.** The variables are `MISE_DATA_DIR`, `MISE_CACHE_DIR`, `MISE_STATE_DIR`, `MISE_TRUSTED_CONFIG_PATHS` and `MISE_YES`. Not: expecting the project to be self-contained; a user-level mise configuration leaks into it, and extra tools at `latest` were installed from one..
9. **Fetch anything a task downloads in one script that is safe for parallel callers.** The script takes a `flock`, downloads and unpacks into a temporary directory beside the target, checks the checksum before it unpacks and renames the tree into place; the other tasks call it. Not: a download-and-unpack in each task that needs the tool, or `unzip -o` into a shared directory; a warm local cache hides the race and a cold one in continuous integration shows it. Test a change to a task that writes the cache with the cache moved aside..
10. **Tests that start the same small script many times are slow on a loaded machine, where each start cost about 0.2 s (observed on 2026-11-28, in the commit that made the tests of the product repository run their subprocesses together).** Start such runs together (a thread pool over `subprocess.run`, or `Popen` for all before waiting), give each its own copy of what it changes and compute once what does not change. Measure with `mise run test -- --durations=20`, twice, and note the load..
11. **A download that arrives wrong fails the install once with "Checksum mismatch"; mise does not fetch it again.** Observed on 2026-11-30: queue runs failed in the setup step on a mismatch for seven tools at once, in 35 to 108 ms, while the lock file was right and other tools installed in the same second; the wrong hash was never the same twice, so it was no fixed error page. mise documents it as a download cut short or changed on the way, to retry (its `docs/errors.md`, not re-read), and its `http_retries` retries only HTTP 5xx, 408, 429 and network failures, not other 4xx (settings page, read 2026-12-09; it does not say that a mismatch is retried). Install through a step that keeps the downloaded archives between runs (`~/.cache/mise/downloads-cas`, keyed by system, mise version, arguments and lock file) and tries the install three times with a pause. What makes the cache safe is `MISE_LOCKED` on every attempt: when locked, mise neither reads nor writes the cache for a download the lock file does not pin, and hands back a kept archive only once it hashes to the lock file's checksum. Not: a token as the fix (it was already given), the setup action's tool cache, or a hand edit of the lock file. Unverified: that such a step works on a hosted run, until a run that used it is read.
12. Unverified: behaviour on a platform other than the one the lockfile was written on. `mise generate devcontainer` was seen to exist and its output was not used..
13. **A worktree has a lifecycle and the disk a budget.** A new worktree is made with `mise run worktree:setup <path> <branch>`, born without `third_party/`: `git worktree add --no-checkout`, then `git sparse-checkout set` in cone mode, then `git checkout`, so no file of a fork is ever written (`aNewWorktreeNeverWritesThirdParty`). Not: a bare `git worktree add`, which writes the whole tree before the `post-checkout` hook thins it, and never thins it in a clone where the hooks are not installed. Claude Code makes its own worktrees with the folders of `worktree.sparsePaths` in `.claude/settings.json`, written by `mise run setup` and checked by `mise run setup:check`; to work on a fork, `mise run third_party:set <name>`. `mise run git:tidy` removes a worktree and its branch when the remote branch is gone, the pull request is merged or closed, or there is no pull request for 7 days, only when it is clean and its HEAD is on the remote, never by force, and expunges its Bazel output base first; it runs after a merge, and `mise run disk:check` fails over 60 GB. `mise run bazel:clean` removes the output bases whose workspace is gone. The limits are thresholds of `requirements/a-local-branch-lives-at-most-seven-days-without-a-pull-request.sysml` and `requirements/worktrees-and-caches-stay-under-the-disk-budget.sysml`. Source: decision `2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget`. Enforcer: the requirements of that decision.
14. **Bazel caches are shared by every worktree and bounded.** `.bazelrc` sets one `--repository_cache` and one `--disk_cache` under `~/.cache`, and `--experimental_disk_cache_gc_max_size` and `--experimental_disk_cache_gc_max_age` for the disk cache (Bazel 9.3.3 lists both under `bazel help build`; the collection runs while the server is idle, after `--experimental_disk_cache_gc_idle_delay`, default 5 minutes). The repository cache has no size limit of its own; the contents of fetched repositories are collected by `--repo_contents_cache_gc_max_age` (default 14 days). Not: one output base per worktree kept after the worktree is gone. Enforcer: `buildsShareOneBoundedCacheInTheHomeDirectory`.

## Questions to answer before proposing

- Is the tool in the mise registry, or does it need a backend?
- Is the version exact and recorded in `mise.lock`?
- Does the task share a file with another task that may run at the same time?
- Does anything write outside the cache directory?
- Does the result depend on the user's own mise configuration?

## Where the result goes

Tools to `mise.toml` (and `mise.lock`, generated); tasks to `mise-tasks/`, one file each; the conventions of the repository to its own skills. Related skills: `using-adrs`, `using-sysml-pilot`, `using-backlog-md`.

## Sources

- https://mise.jdx.dev/tasks/task-discovery.html: `task_config.includes` (paths, globs, remote URLs), TOML task files holding only tasks, the list replacing the default task folders. Read 2026-12-11, mise version 2026.11.10.
- https://mise.jdx.dev/tasks/task-configuration.html: `task_config.includes`, `task_config.dir`, the default `dir` of a task (`{{ config_root }}`). Read 2026-12-11, mise version 2026.11.10.
- https://mise.jdx.dev/tasks/file-tasks.html: file tasks and their `#MISE` header lines (`description`, `depends`). Read 2026-12-09, mise version 2026.11.16 (the one pinned in a workflow).
- https://mise.jdx.dev/dev-tools/mise-lock.html: `lockfile = true`, what `mise.lock` records per platform, `MISE_LOCKED`, and the sidecar `.mise/locks/` for npm and PyPI graphs. Read 2026-12-09, mise version 2026.11.16.
- https://mise.jdx.dev/dev-tools/backends/github.html: the `github` backend, exact versions, `rename_exe` and how downloads are checked. Read 2026-12-09, mise version 2026.11.16.
- https://mise.jdx.dev/cli/generate/git-pre-commit.html: `--hook`, `--task`, `--write` and the message file passed to a commit-msg hook. Read 2026-12-09, mise version 2026.11.16.
- https://mise.jdx.dev/configuration/settings.html: `http_retries` and the download cache; the first 100,000 characters only, so `trusted_config_paths`, `yes` and `locked` were not read. Read 2026-12-09, mise version 2026.11.16.
- https://git-scm.com/docs/git-sparse-checkout: cone mode (the default, `set` writes the patterns of the worktree). Read 2026-12-09, git version 2.55.0.
- https://git-scm.com/docs/git-worktree: `--no-checkout`, `remove` refusing an unclean or locked worktree without `--force`, `prune`, `extensions.worktreeConfig`. Read 2026-12-09, git version 2.55.0.
