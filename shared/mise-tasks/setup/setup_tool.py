"""Install and check the adapters of the neutral hooks (hooks/README.md).

Two adapters are installed in a project: the git hooks, by the manager (`lefthook install`,
checked by `lefthook check-install`), and the entry of Claude Code's PreToolUse hook on Bash in
`.claude/settings.json` (committed, shared by every clone and worktree), which names the adapter script of this repository. The logic that
decides what the entry is, how it is merged and when it has drifted is a function of its inputs;
the tests feed it deliberately wrong settings.
"""

import argparse
import json
import subprocess
import sys
from pathlib import Path

SHARED = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(Path(__file__).resolve().parents[1] / "worktrees")]

import worktrees_tool

ADAPTER = "hooks/adapters/claude/pre-bash"
SETTINGS = ".claude/settings.json"


def adapter_command(project, shared=SHARED):
    """The command of the entry: the adapter script, by a path from the project directory
    that Claude Code names in CLAUDE_PROJECT_DIR (the repository itself, or its `shared/` pointer)."""
    relative = (Path(shared) / ADAPTER).relative_to(Path(project).resolve())
    return f'"$CLAUDE_PROJECT_DIR"/{relative}'


def entry(command):
    return {"matcher": "Bash", "hooks": [{"type": "command", "command": command}]}


def has_entry(settings, command):
    groups = settings.get("hooks", {}).get("PreToolUse", [])
    return any(
        group.get("matcher") == "Bash"
        and any(
            h == {"type": "command", "command": command} for h in group.get("hooks", [])
        )
        for group in groups
    )


def merged(settings, command):
    """The settings with the entry added once; everything else is left as it is."""
    if has_entry(settings, command):
        return settings
    result = json.loads(json.dumps(settings))
    result.setdefault("hooks", {}).setdefault("PreToolUse", []).append(entry(command))
    return result


def claude_drift(settings, command, adapter_path):
    """What no longer matches: the entry is missing or names another command, or the adapter
    it names is not an executable file."""
    faults = []
    if not has_entry(settings, command):
        faults.append(f"{SETTINGS} does not hold the entry that calls {command}")
    adapter = Path(adapter_path)
    if not (adapter.is_file() and adapter.stat().st_mode & 0o111):
        faults.append(f"{adapter} is not an executable file")
    return faults


SESSION_COMMAND = "mise run session:tidy"


def session_entry(command=SESSION_COMMAND):
    return {"hooks": [{"type": "command", "command": command}]}


def has_session_entry(settings, command=SESSION_COMMAND):
    groups = settings.get("hooks", {}).get("SessionStart", [])
    return any(
        {"type": "command", "command": command} in group.get("hooks", [])
        for group in groups
    )


def top_level_directories(project):
    """The tracked top-level directories of HEAD, [] outside a git repository."""
    out = subprocess.run(
        ["git", "-C", str(project), "ls-tree", "-d", "--name-only", "HEAD"],
        capture_output=True,
        text=True,
        check=False,
    )
    return [line for line in out.stdout.splitlines() if line]


def with_worktree_settings(settings, directories):
    """The settings with the session entry and the folders a worktree of Claude Code checks out
    (`worktree.sparsePaths`: the folders to include, so every top-level folder but the excluded);
    everything else is left as it is."""
    result = json.loads(json.dumps(settings))
    if not has_session_entry(result):
        result.setdefault("hooks", {}).setdefault("SessionStart", []).append(
            session_entry()
        )
    if directories:
        result.setdefault("worktree", {})["sparsePaths"] = (
            worktrees_tool.sparse_directories(directories)
        )
    return result


def worktree_drift(settings, directories):
    """What no longer matches: the session entry, or a top-level folder missing from the list."""
    faults = []
    if not has_session_entry(settings):
        faults.append(
            f"{SETTINGS} does not hold the SessionStart entry {SESSION_COMMAND}"
        )
    wanted = worktrees_tool.sparse_directories(directories) if directories else None
    if wanted is not None and settings.get("worktree", {}).get("sparsePaths") != wanted:
        faults.append(
            f"{SETTINGS} worktree.sparsePaths is not the list of top-level folders"
        )
    return faults


def read_settings(path):
    path = Path(path)
    return json.loads(path.read_text()) if path.exists() else {}


def install_claude(project, shared=SHARED):
    command = adapter_command(project, shared)
    path = Path(project) / SETTINGS
    settings = read_settings(path)
    result = with_worktree_settings(
        merged(settings, command), top_level_directories(project)
    )
    if result != settings:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(result, indent=2) + "\n")
    return command


def run_lefthook(project, *arguments):
    return subprocess.run(["lefthook", *arguments], cwd=project, check=False).returncode


def project_directory():
    top = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"],
        capture_output=True,
        text=True,
        check=False,
    ).stdout.strip()
    return Path(top or ".").resolve()


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("action", choices=["install", "check"])
    parser.add_argument("--project", type=Path, default=None)
    args = parser.parse_args(argv)
    project = (args.project or project_directory()).resolve()
    if args.action == "install":
        if run_lefthook(project, "install") != 0:
            return 1
        print(f"git hooks installed; Claude Code entry: {install_claude(project)}")
        return 0
    faults = claude_drift(
        read_settings(project / SETTINGS),
        adapter_command(project),
        SHARED / ADAPTER,
    )
    faults += worktree_drift(
        read_settings(project / SETTINGS), top_level_directories(project)
    )
    if run_lefthook(project, "check-install") != 0:
        faults.append("the git hooks are not installed or no longer match lefthook.yml")
    for fault in faults:
        print(f"setup:check: {fault}; run mise run setup", file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
