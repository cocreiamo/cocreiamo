"""Work branches are short-lived (skills/working-modes/SKILL.md, rule 10).

  branches_check.py [--root DIR] [--today YYYY-MM-DD]

Reads the branches of the remote that the clone holds (`refs/remotes/origin`, with their last
commit day) and reports every work branch whose last commit is older than LIMITS. It reports
and never deletes: what to do with a branch is its owner's. A work branch is a claim
(`work/<record>`) or a branch named `<conventional type>/<slug>`; the branches of the tools,
`backport/*`, `green/*` and `main` have a life of their own. Standard library only; each
decision is a function of its inputs, and the clock is a parameter.
"""

import argparse
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

LIMITS = {"maxDaysWorkBranch": 2}
WORK_BRANCH = re.compile(
    r"^(work|build|chore|ci|docs|feat|fix|perf|refactor|revert|style|test)/"
)


def branch_faults(branches, today, limit=None):
    """A sentence per work branch whose last commit is older than the limit, in days.
    `branches` is a list of (name, day of the last commit)."""
    limit = LIMITS["maxDaysWorkBranch"] if limit is None else limit
    faults = []
    for name, day in sorted(branches):
        if not WORK_BRANCH.match(name):
            continue
        age = (today - day).days
        if age > limit:
            faults.append(
                f"{name}: last commit {age} days ago, over the {limit} days of a work"
                " branch: merge it, or close its pull request and delete it"
            )
    return faults


def remote_branches(root):
    """[(name, day of the last commit)] of refs/remotes/origin in the clone."""
    out = subprocess.run(
        ["git", "-C", str(root), "for-each-ref"]
        + ["--format=%(refname:short) %(committerdate:short)", "refs/remotes/origin"],
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    branches = []
    for line in out.splitlines():
        name, _, day = line.rpartition(" ")
        name = name.removeprefix("origin/")
        if name in ("origin", "HEAD") or not day:
            continue
        branches.append((name, date.fromisoformat(day)))
    return branches


def run(root, today):
    faults = branch_faults(remote_branches(root), today)
    for fault in faults:
        print(fault)
    if faults:
        print(f"{len(faults)} work branch(es) older than the limit; none deleted.")
    return 1 if faults else 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=".")
    parser.add_argument("--today", default=None)
    args = parser.parse_args(argv)
    today = date.fromisoformat(args.today) if args.today else date.today()
    return run(Path(args.root), today)


if __name__ == "__main__":
    sys.exit(main())
