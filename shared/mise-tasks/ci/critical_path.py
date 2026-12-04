"""The critical path of the commit moment, read from the runs of the default branch
(requirement criticalPathOfTheCommitMomentWithinBudget).

  critical_path.py [--workflow ci.yml] [--branch main] [--runs 10] [--budget SECONDS]

The path of a run is the time from its start to the end of its last job, as the platform
reports the jobs. The median of the last completed, successful runs is compared with the
budget; the check fails when it is above. The budget is the threshold of the requirement
(the test compares the two), and the default is that threshold, never a larger one.
Standard library only; the platform is read through `gh`, and the decisions are functions
of what they are given.
"""

import argparse
import json
import statistics
import subprocess
import sys
from datetime import datetime

BUDGET_SECONDS = 300


def seconds_between(start, end):
    return (datetime.fromisoformat(end) - datetime.fromisoformat(start)).total_seconds()


def critical_path_seconds(run):
    """From the start of the run to the end of the last of its jobs that completed."""
    ends = [job["completedAt"] for job in run["jobs"] if job.get("completedAt")]
    return seconds_between(run["startedAt"], max(ends)) if ends else None


def path_faults(runs, budget):
    """The runs' median path above the budget, and no run to measure."""
    paths = [p for p in map(critical_path_seconds, runs) if p is not None]
    if not paths:
        return ["no completed run to measure"]
    median = statistics.median(paths)
    if median > budget:
        what = f"the median critical path of {len(paths)} runs is {median:.0f} s, above the budget of {budget} s"
        return [
            what
            + "; read the jobs of the slowest run and move work off the longest chain of `needs`"
        ]
    return []


def gh_json(*args):
    done = subprocess.run(["gh", *args], check=True, capture_output=True, text=True)
    return json.loads(done.stdout)


def read_runs(workflow, branch, count):
    listed = gh_json(
        "run", "list", "--workflow", workflow, "--branch", branch,
        "--status", "completed", "--limit", str(count * 3),
        "--json", "databaseId,conclusion,startedAt",
    )  # fmt: skip
    runs = []
    for item in listed:
        if item["conclusion"] != "success":
            continue
        jobs = gh_json("run", "view", str(item["databaseId"]), "--json", "jobs")["jobs"]
        runs.append({"startedAt": item["startedAt"], "jobs": jobs})
        if len(runs) == count:
            break
    return runs


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workflow", default="ci.yml")
    parser.add_argument("--branch", default="main")
    parser.add_argument("--runs", type=int, default=10)
    parser.add_argument("--budget", type=int, default=BUDGET_SECONDS)
    args = parser.parse_args(argv)
    faults = path_faults(read_runs(args.workflow, args.branch, args.runs), args.budget)
    for fault in faults:
        print(fault, file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
