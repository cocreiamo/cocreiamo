"""The lifecycle of worktrees, local branches and the disk they use (architecture/decisions/
2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget.md).

  worktrees_tool.py sparse [--worktree DIR]       check out a new worktree without third_party/
  worktrees_tool.py third-party NAME...           include third_party/NAME in this worktree
  worktrees_tool.py tidy [--dry-run] [--today D]  remove finished worktrees and branches, never by force
  worktrees_tool.py disk [--budget GB]            report the disk of worktrees and caches; fail over budget
  worktrees_tool.py orphans [--dry-run]           remove the Bazel output bases whose workspace is gone

Standard library only. Every decision is a function of the facts it is given (the clock
included); the commands only gather facts and act on the answer.
"""

import argparse
import fcntl
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

LIMITS = {
    "maxDaysLocalBranchWithoutPullRequest": 7,
    "maxGigabytesOfWorktreesAndCaches": 60,
}
EXCLUDED = ("third_party",)
MARKER = "cocreiamo.sparse"
FINISHED = ("MERGED", "CLOSED")
CLAUDE_LOCK = re.compile(r"^claude agent \S+ \(pid (\d+)")


def sparse_directories(top_level, excluded=EXCLUDED):
    """The directories a cone checkout keeps: every tracked top-level directory but the excluded."""
    return sorted(d for d in top_level if d not in excluded)


def unlockable(reason, alive):
    """Only the lock Claude Code takes for an agent, and only when that agent's process is gone."""
    match = CLAUDE_LOCK.match(reason)
    return bool(match) and not alive(int(match.group(1)))


def verdict(w, today, limit=None):
    """('remove' | 'keep' | 'stale', reason) for one worktree or branch, from its facts.

    It goes only when it is clean and its HEAD is contained in a branch of the remote (nothing is
    lost), and either its work is finished (upstream gone, pull request merged or closed) or it has
    no pull request and its last commit is older than the limit."""
    limit = LIMITS["maxDaysLocalBranchWithoutPullRequest"] if limit is None else limit
    if w.get("current"):
        return "keep", "the session works here"
    if w.get("pr_state") == "OPEN":
        return "keep", "its pull request is open"
    finished = bool(w.get("upstream_gone")) or w.get("pr_state") in FINISHED
    age = (today - w["last_commit"]).days
    stale = w.get("pr_state") is None and not finished and age > limit
    if not (finished or stale):
        return "keep", "its work is in progress"
    if not w.get("on_remote"):
        if stale:
            return "stale", (
                f"no pull request for {age} days and commits only here: push it and open one"
            )
        return "keep", "its HEAD is in no branch of the remote"
    if not w.get("clean", True):
        return "keep", "it holds changes that are not committed"
    locked = w.get("locked")
    if locked and not unlockable(locked, w.get("alive", lambda _: True)):
        return "keep", f"locked: {locked}"
    return "remove", "finished" if finished else f"no pull request for {age} days"


def orphaned_bases(bases, exists, alive):
    """The output bases whose workspace is gone and whose Bazel server is not running.
    `bases` maps a base directory to (workspace path, server pid or None)."""
    return sorted(
        base
        for base, (workspace, pid) in bases.items()
        if workspace and not exists(workspace) and not (pid and alive(pid))
    )


def over_budget(sizes, budget_gb):
    """A sentence when the sizes (name -> bytes) together exceed the budget, else nothing."""
    total = sum(sizes.values())
    if total <= budget_gb * 1024**3:
        return []
    message = (
        f"worktrees and caches use {total / 1024**3:.1f} GB, over the budget of {budget_gb} GB:"
        " run mise run git:tidy, then remove the worktrees listed above that are finished"
    )
    return [message]


def run(args, cwd=None, check=True, stdin=None):
    return subprocess.run(
        args, cwd=cwd, capture_output=True, text=True, check=check, input=stdin
    )


def git(where, *args, check=True, stdin=None):
    return run(["git", "-C", str(where), *args], check=check, stdin=stdin)


def pid_alive(pid):
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    return True


def git_dirs(where):
    own = git(where, "rev-parse", "--absolute-git-dir").stdout.strip()
    common = git(
        where, "rev-parse", "--path-format=absolute", "--git-common-dir"
    ).stdout.strip()
    return Path(own).resolve(), Path(common).resolve()


def sparse(where):
    """Check out a linked worktree without the excluded folders, once. The main checkout, a
    worktree where it was done (or undone by hand) and one Claude Code made sparse are left as
    they are."""
    own, common = git_dirs(where)
    if own == common:
        return "the main checkout is left whole"
    if git(where, "config", "--get", MARKER, check=False).stdout.strip():
        return "already decided for this worktree"
    if (
        git(where, "config", "--get", "core.sparseCheckout", check=False).stdout.strip()
        == "true"
    ):
        return "already sparse"
    tops = git(where, "ls-tree", "-d", "--name-only", "HEAD").stdout.split("\n")
    folders = sparse_directories([t for t in tops if t])
    git(where, "sparse-checkout", "set", "--stdin", stdin="\n".join(folders) + "\n")
    git(where, "config", "--worktree", MARKER, "applied")
    return f"sparse checkout of {len(folders)} folders, without {', '.join(EXCLUDED)}"


def third_party(where, names):
    for name in names:
        if not re.fullmatch(r"[A-Za-z0-9._-]+", name):
            raise SystemExit(f"not the name of a folder of third_party/: {name}")
    git(where, "sparse-checkout", "add", *[f"third_party/{n}" for n in names])


def worktrees(root):
    """[{path, branch, locked}] of `git worktree list --porcelain`; the first is the main one."""
    found = []
    for line in git(root, "worktree", "list", "--porcelain").stdout.splitlines():
        key, _, value = line.partition(" ")
        if key == "worktree":
            found.append({"path": Path(value), "branch": None, "locked": None})
        elif key == "branch" and found:
            found[-1]["branch"] = value.removeprefix("refs/heads/")
        elif key == "locked" and found:
            found[-1]["locked"] = value or "locked"
    return found


def pull_requests(root):
    """{branch: state}, preferring OPEN over MERGED over CLOSED; {} when gh cannot be asked."""
    result = run(
        ["gh", "pr", "list", "--state", "all", "--limit", "500"]
        + ["--json", "headRefName,state"],
        cwd=root,
        check=False,
    )
    if result.returncode != 0:
        return {}
    rank = {"OPEN": 0, "MERGED": 1, "CLOSED": 2}
    states = {}
    for pr in json.loads(result.stdout or "[]"):
        name, state = pr["headRefName"], pr["state"]
        if name not in states or rank.get(state, 9) < rank.get(states[name], 9):
            states[name] = state
    return states


def facts(where, rev, branch, prs, gone):
    sha = git(where, "rev-parse", rev).stdout.strip()
    day = git(where, "log", "-1", "--format=%cs", rev).stdout.strip()
    return {
        "pr_state": prs.get(branch) if branch else None,
        "upstream_gone": branch in gone,
        "on_remote": bool(git(where, "branch", "-r", "--contains", sha).stdout.strip()),
        "last_commit": date.fromisoformat(day),
        "alive": pid_alive,
    }


def tidy(root, today, dry_run=False, cwd=None):
    lines = []
    git(root, "fetch", "--prune", "--quiet", check=False)
    prs = pull_requests(root)
    refs = git(
        root,
        "for-each-ref",
        "--format=%(refname:short) %(upstream:track)",
        "refs/heads",
    ).stdout.splitlines()
    gone = {r.split()[0] for r in refs if r.endswith("[gone]")}
    here = Path(cwd or Path.cwd()).resolve()
    entries = worktrees(root)
    for entry in entries[1:]:
        path = entry["path"]
        if not path.is_dir():
            continue
        w = facts(path, "HEAD", entry["branch"], prs, gone)
        w["current"] = here == path.resolve() or path.resolve() in here.parents
        w["clean"] = git(path, "status", "--porcelain").stdout.strip() == ""
        w["locked"] = entry["locked"]
        answer, reason = verdict(w, today)
        label = f"{path} ({entry['branch'] or 'detached'})"
        lines.append(f"{answer}: {label}: {reason}")
        if answer != "remove" or dry_run:
            continue
        if (path / "bazel-out").is_symlink():
            run(["bazelisk", "clean", "--expunge"], cwd=path, check=False)
        if entry["locked"]:
            git(root, "worktree", "unlock", str(path), check=False)
        if git(root, "worktree", "remove", str(path), check=False).returncode != 0:
            lines.append(f"keep: {label}: git refused to remove it")
        elif entry["branch"]:
            git(root, "branch", "-D", entry["branch"], check=False)
    held = {e["branch"] for e in entries}
    for ref in refs:
        name = ref.split()[0]
        if name in held:
            continue
        w = facts(root, name, name, prs, gone)
        w.update(current=False, clean=True, locked=None)
        answer, reason = verdict(w, today)
        if answer == "keep":
            continue
        lines.append(f"{answer}: branch {name}: {reason}")
        if answer == "remove" and not dry_run:
            git(root, "branch", "-D", name, check=False)
    if not dry_run:
        git(root, "worktree", "prune")
    return lines + remove_orphans(dry_run)


def bazel_user_root():
    default = (
        Path.home() / ".cache" / "bazel" / f"_bazel_{os.environ.get('USER', 'user')}"
    )
    return Path(os.environ.get("BAZEL_USER_ROOT") or default)


def read_bases(user_root):
    bases = {}
    if not user_root.is_dir():
        return bases
    for base in user_root.iterdir():
        marker = base / "DO_NOT_BUILD_HERE"
        if not marker.is_file():
            continue
        pidfile = base / "server" / "server.pid.txt"
        text = pidfile.read_text().strip() if pidfile.is_file() else ""
        bases[base] = (
            marker.read_text().strip(),
            int(text) if text.isdigit() else None,
        )
    return bases


def remove_orphans(dry_run=False, user_root=None):
    bases = read_bases(user_root or bazel_user_root())
    lines = []
    for base in orphaned_bases(bases, lambda p: Path(p).exists(), pid_alive):
        lines.append(f"remove: Bazel output base {base}: its workspace is gone")
        if not dry_run:
            shutil.rmtree(base, ignore_errors=True)
    return lines


def size_of(path):
    if not Path(path).exists():
        return 0
    out = run(["du", "-sk", "--", str(path)], check=False).stdout.split()
    return int(out[0]) * 1024 if out else 0


def disk_sizes(root, cache_dirs):
    sizes = {
        str(e["path"]): size_of(e["path"])
        for e in worktrees(root)[1:]
        if e["path"].is_dir()
    }
    for cache in cache_dirs:
        sizes[str(cache)] = size_of(cache)
    return sizes


def default_caches():
    cache = Path.home() / ".cache"
    return [cache / "bazel", cache / "bazel-repo"]


def take_lock(root):
    """One tidy at a time on the machine: sessions start together."""
    _, common = git_dirs(root)
    handle = (common / "cocreiamo-tidy.lock").open("w")
    try:
        fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        return None
    return handle


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "action", choices=["sparse", "third-party", "tidy", "disk", "orphans"]
    )
    parser.add_argument("names", nargs="*")
    parser.add_argument("--worktree", type=Path, default=Path.cwd())
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--today", type=date.fromisoformat, default=date.today())
    parser.add_argument(
        "--budget", type=int, default=LIMITS["maxGigabytesOfWorktreesAndCaches"]
    )
    args = parser.parse_args(argv)
    root = args.worktree
    if args.action == "sparse":
        print(f"worktree:sparse: {sparse(root)}")
    elif args.action == "third-party":
        third_party(root, args.names)
    elif args.action == "orphans":
        print("\n".join(remove_orphans(args.dry_run)) or "no orphaned output base")
    elif args.action == "tidy":
        held = take_lock(root)
        if held is None:
            print("git:tidy: another run is tidying")
            return 0
        print("\n".join(tidy(root, args.today, args.dry_run)) or "nothing to tidy")
    else:
        sizes = disk_sizes(root, default_caches())
        for name, size in sorted(sizes.items(), key=lambda item: -item[1])[:10]:
            print(f"{size / 1024**3:7.1f} GB  {name}")
        print(
            f"{sum(sizes.values()) / 1024**3:7.1f} GB  total, budget {args.budget} GB"
        )
        faults = over_budget(sizes, args.budget)
        for fault in faults:
            print(f"disk:check: {fault}", file=sys.stderr)
        return 1 if faults else 0
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
