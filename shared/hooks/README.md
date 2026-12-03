# Neutral hooks

The checks that stand between an agent or a person and a mistake, written once, for no tool. A tool never contains them: it calls them through a thin adapter (`skills/keeping-tools-replaceable/SKILL.md`).

## The contract

A hook is a plain executable file at the top of this directory, one check each.

| Line | Content                                                                                          |
| ---- | ------------------------------------------------------------------------------------------------ |
| 1    | a shebang                                                                                        |
| 2    | `# input: command` (the command text on standard input) or `# input: files` (paths as arguments) |

- Exit 0 allows. Exit 2 refuses, with one line on standard error that says what was refused and what to do. Any other status means the hook itself failed, and an adapter treats it as a refusal.
- An empty command is allowed, with no output.
- A hook knows nothing of any vendor: it reads no tool's JSON and names no tool in its reason. An adapter passes only the command, never a description.
- `lib/` holds what hooks share by sourcing; it is not a hook. No hook of the kind `files` exists yet.

`mise run test` finds every hook here and requires the line 2, the empty input, and a test with its `_detects_violation` companion.

## How a command is read

`lib/commands.sh` gives the command text to the adopted shell parser (shfmt, its syntax tree as JSON, pinned in `mise.toml`) and `lib/commands.jq` walks the tree. A hook judges the commands of that tree, never the raw text: a phrase inside a commit message, a search pattern, a here-document or a comment is data. The walk finds commands in every branch, block, subshell, function body and command substitution, and knows exactly which are inside a for, while or until loop (the condition and the body, never what follows). Line continuations are the parser's. The script of `bash -c` and `sh -c` and the words of `eval` are read the same way, and so is the command after the wrappers `sudo`, `env`, `nohup`, `command`, `exec`, `nice`, `ionice`, `stdbuf`, `setsid`, `timeout`, `xargs` and `watch` (which counts as a loop), with their options, long and short; `env -S` string and `watch "command line"` are read as command lines. An unquoted backslash is removed as a shell removes it (`\rm` is `rm`). A text that is not valid shell is refused, because nothing can be judged.

What is not seen, and is for the reviewer:

- a command built from a variable, or by `eval` of a string built in pieces; `${VAR:-default}` is read as `${VAR}`, and a `..` in a path is resolved by text, never by the file system;
- a program in another language (`python3 -c`, `python3 - <<EOF`, `node -e`) that loops and calls `gh`, because only its raw text could be read; a script run from a file, an alias, a function defined in an earlier command;
- a command that another program reads from its input or does itself: `xargs` fed by a pipe, `find -delete` and `find -exec rm -rf {} +` (the target is the path given to `find`), a here-document given to a program that is not a shell;
- a wrapper not listed above;
- more than five levels of `bash -c` or `eval`.

A rule about words alone (a forbidden command or flag) belongs in the rule file of a safety tool that can express it, once one is adopted for the organization; a script stays for what that cannot express, such as a loop whose body calls something.

## The hooks

| Hook                                    | Reads   | Refuses                                                                                                                                                                                                                                                                  |
| --------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `refuse-recursive-rm-of-temporary-root` | command | `rm -r` of `/tmp`, `/var/tmp`, `$TMPDIR` or a glob under one                                                                                                                                                                                                             |
| `refuse-sleep-loop`                     | command | a for, while or until loop whose body calls `sleep`                                                                                                                                                                                                                      |
| `refuse-bare-python`                    | command | a command whose program is `python` or `python3`: an interpreter runs inside a mise task                                                                                                                                                                                 |
| `refuse-github-polling`                 | command | a loop (or `watch`) that reads a run, a pull request or `gh api`; `gh run watch` and `gh pr checks --watch`, whatever the interval. The message says to wait on the event with the repository's waiting command if it has one, otherwise to read once after a fixed wait |

## The adapters

| Tool        | Adapter                                           | Installed by                                                              |
| ----------- | ------------------------------------------------- | ------------------------------------------------------------------------- |
| Claude Code | `hooks/adapters/claude/pre-bash`, called in place | `mise run setup`: one entry in the committed `.claude/settings.json`      |
| git         | `lefthook.yml`, run by lefthook                   | `mise run setup`: `lefthook install`; it runs `git diff --cached --check` |

`mise run setup` is idempotent; `mise run setup:check` fails, naming what drifted, when an installed adapter no longer matches its source. Where a repository generates its `.claude/settings.json`, the generator writes the same entry and `setup:check` finds it missing when it does not. A product calls `shared/mise-tasks/setup/install` and writes its own `lefthook.yml` with the same calls by the path `shared/hooks/...`. The file `.claude/settings.local.json` stays for what a person overrides for themselves.

To call the hooks from the user settings of Claude Code, point the Bash PreToolUse hook at `hooks/adapters/claude/pre-bash` of a checkout of this repository. The adapter finds `hooks/` two directories above itself; `COCREIAMO_HOOKS_DIR` names another directory. An input that is not the JSON object the tool sends is refused, not let through. The adapter runs every hook without `BASH_ENV` and `ENV`: a guard does not run the startup code of the person's shell. Measured on 2026-11-30 with an nvm script in `BASH_ENV`, one adapter call of a short command took about 1.04 s with the hooks inheriting it, 0.45 s now, and 0.27 s when the caller has none; the cost grows with every hook and command.

## Why lefthook, why shfmt

Read on 2026-11-30.

- Git hook manager: lefthook is MIT, a single binary without dependencies (its README), at 2.2.4 released 2026-11-26 and pushed the same day, on the mise registry as `aqua:evilmartians/lefthook`. A job calls any command (`run:`) and `lefthook check-install` fails when the installed hooks differ from the configuration (`docs/configuration/run.md`, `docs/usage/commands/check-install.md`). pre-commit is MIT, Python, 4.7.0; prek is MIT, Rust, 0.5.12; husky is MIT, JavaScript, last release 2024-11-18. What each needs to run, beyond its language, was not read.
- Shell parser: shfmt (`mvdan/sh`) is BSD-3-Clause, Go, a single binary, 3.14.1 released 2026-09-06 and pushed 2026-11-30, on the mise registry as `aqua:mvdan/sh`; its manual (`cmd/shfmt/shfmt.1.scd`) documents `--to-json`, the syntax tree as typed JSON with a schema in `syntax/typedjson/schema.json`. It parses here-documents, comments and line continuations itself. bashlex is GPL-3.0, Python, last pushed 2024-04-08, with no release. tree-sitter-bash is MIT, a C grammar, 0.25.1 released 2025-12-02, and needs a runtime or the tree-sitter command to read it; how it prints a tree was not read. The parser inside cc-safety-net was not read.
