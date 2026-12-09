"""The four DORA measures, computed from the data GitHub already holds (requirements
`deploymentFrequencyIsMergesToTheMainLinePerWeek`, `changeLeadTimeIsFromFirstCommitToDone`,
`changeFailureRateIsDoneItemsWithALinkedProblemReport` and
`failedDeploymentRecoveryTimeIsProblemReportOpenedToDone` name the measures of the work
records; this one reads the run data of the pipeline, which is where the deploys of this
monorepo are).

  dora_report.py [--since YYYY-MM-DD] [--until YYYY-MM-DD] [--write FILE] [--json] [--root DIR]

Sources, all read through `gh api` with a token that may only read (`actions: read`,
`pull-requests: read`, `contents: read`; the default token of a job, nothing more):

  deployment                 a completed run, on `main`, of a workflow of DEPLOY_WORKFLOWS
                             (the apply of the infrastructure and the deploy of each Worker)
  deployment frequency       successful deployments per ISO week (UTC) of the run's start
  change lead time           median minutes from the first commit of a merged pull request to
                             its merge into `main`, per week of the merge; the deploy that
                             follows the merge is the pipeline's and is not added
  change failure rate        failed deployments over completed deployments of the week
  time to restore            median minutes from a failed deployment to the next successful run
                             of the same workflow on `main`, per week of the failure; a failure
                             not yet followed by a success is counted as open, never as zero
  incidents                  the work records of type `problem-report`: opened in the period,
                             and the median minutes to `done` (the git history of the record)

A cancelled or skipped run is not a deployment and not a failure. A week with no deployment
has no failure rate and no restore time: the value is empty, never zero. No target value is
stated; the founder sets the threshold. Standard library only.
"""

import argparse
import json
import os
import statistics
import subprocess
import sys
import urllib.parse
from datetime import UTC, date, datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "work")]

# The workflows whose run on `main` is a deployment: the infrastructure applied by the
# pipeline and the Workers deployed by it. A workflow added to deploy something is added here.
DEPLOY_WORKFLOWS = (
    "apply.yml",
    "deploy-build-cache.yml",
    "deploy-sites.yml",
    "deploy-status.yml",
)
DEFAULT_SINCE = "2026-11-27"
DEFINITION_VERSION = "1"

PULLS_QUERY = """
query($owner: String!, $name: String!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequests(states: MERGED, baseRefName: "main", first: 100, after: $endCursor,
                 orderBy: {field: UPDATED_AT, direction: DESC}) {
      nodes { number mergedAt commits(first: 1) { nodes { commit { authoredDate } } } }
      pageInfo { hasNextPage endCursor }
    }
  }
}
"""


def moment(text):
    """The aware datetime of an ISO 8601 text (a trailing Z allowed), or None."""
    try:
        parsed = datetime.fromisoformat(text)
    except AttributeError, TypeError, ValueError:
        return None
    return parsed if parsed.tzinfo else parsed.replace(tzinfo=UTC)


def week_of(when):
    """The ISO week label of a datetime, in UTC."""
    year, number, _ = when.astimezone(UTC).isocalendar()
    return f"{year}-W{number:02d}"


def weeks_between(since, until):
    """The ISO week labels from the week of `since` to the week of `until`, oldest first."""
    found, day = [], since - timedelta(days=since.weekday())
    while day <= until:
        year, number, _ = day.isocalendar()
        found.append(f"{year}-W{number:02d}")
        day += timedelta(days=7)
    return found


def minutes(start, end):
    return round((end - start).total_seconds() / 60)


def median(values):
    return round(statistics.median(values)) if values else None


def in_period(when, since, until):
    day = when.astimezone(UTC).date()
    return since <= day <= until


def deployments(runs):
    """The deployments among `runs`, [{workflow, conclusion, started, finished}] each:
    the completed ones that succeeded or failed, oldest start first."""
    found = []
    for run in runs:
        started, finished = moment(run.get("started")), moment(run.get("finished"))
        if run.get("conclusion") not in ("success", "failure") or not started:
            continue
        found.append({**run, "started": started, "finished": finished or started})
    return sorted(found, key=lambda run: run["started"])


def restores(deploys):
    """[(failure start, minutes to the next success of the same workflow or None)] for each
    failed deployment."""
    found = []
    for index, run in enumerate(deploys):
        if run["conclusion"] != "failure":
            continue
        later = next(
            (
                other
                for other in deploys[index + 1 :]
                if other["workflow"] == run["workflow"]
                and other["conclusion"] == "success"
            ),
            None,
        )
        found.append(
            (
                run["started"],
                minutes(run["started"], later["finished"]) if later else None,
            )
        )
    return found


def lead_times(pulls):
    """[(merge time, minutes from the first commit to the merge)] of the merged pull
    requests that name both moments."""
    found = []
    for pull in pulls:
        merged, first = moment(pull.get("merged")), moment(pull.get("first_commit"))
        if merged and first and merged >= first:
            found.append((merged, minutes(first, merged)))
    return found


def weekly(runs, pulls, since, until):
    """{week: {measure: value}} for every week of the period; a value with nothing to
    measure is None."""
    deploys = [d for d in deployments(runs) if in_period(d["started"], since, until)]
    table = {}
    for week in weeks_between(since, until):
        table[week] = {
            "deployments": 0,
            "failed_deployments": 0,
            "lead_minutes": [],
            "restore_minutes": [],
            "open_failures": 0,
        }
    for run in deploys:
        row = table[week_of(run["started"])]
        row[
            "deployments" if run["conclusion"] == "success" else "failed_deployments"
        ] += 1
    for merged, lead in lead_times(pulls):
        if in_period(merged, since, until):
            table[week_of(merged)]["lead_minutes"].append(lead)
    for started, restore in restores(deployments(runs)):
        if not in_period(started, since, until):
            continue
        row = table[week_of(started)]
        if restore is None:
            row["open_failures"] += 1
        else:
            row["restore_minutes"].append(restore)
    result = {}
    for week, row in table.items():
        completed = row["deployments"] + row["failed_deployments"]
        result[week] = {
            "deployment_frequency": row["deployments"],
            "change_lead_time_minutes": median(row["lead_minutes"]),
            "change_failure_rate": (
                round(row["failed_deployments"] / completed, 3) if completed else None
            ),
            "time_to_restore_minutes": median(row["restore_minutes"]),
            "open_failures": row["open_failures"],
        }
    return result


# ---- What GitHub holds -------------------------------------------------------------


def gh_lines(*args):
    """The lines of `gh api` output; a failure is raised, never read as an empty history."""
    result = subprocess.run(
        ["gh", "api", *args], check=False, capture_output=True, text=True
    )
    if result.returncode:
        raise RuntimeError(f"gh api {args[0]}: {result.stderr.strip()}")
    return [line for line in result.stdout.splitlines() if line.strip()]


def fetch_runs(repo, since):
    """The completed runs on `main` of every deploy workflow since `since`."""
    created = urllib.parse.quote(f">={since.isoformat()}")
    runs = []
    for workflow in DEPLOY_WORKFLOWS:
        path = (
            f"repos/{repo}/actions/workflows/{workflow}/runs"
            f"?branch=main&status=completed&per_page=100&created={created}"
        )
        template = (
            ".workflow_runs[] | {conclusion, started: .run_started_at, "
            "finished: .updated_at}"
        )
        for line in gh_lines("--paginate", path, "-q", template):
            runs.append({**json.loads(line), "workflow": workflow})
    return runs


def fetch_pulls(repo):
    """The merged pull requests to `main`: when merged and when the first commit was made."""
    owner, _, name = repo.partition("/")
    template = (
        ".data.repository.pullRequests.nodes[] | {number, merged: .mergedAt, "
        "first_commit: .commits.nodes[0].commit.authoredDate}"
    )
    lines = gh_lines(
        "graphql",
        "--paginate",
        "-f",
        f"query={PULLS_QUERY}",
        "-F",
        f"owner={owner}",
        "-F",
        f"name={name}",
        "-q",
        template,
    )
    return [json.loads(line) for line in lines]


def repository():
    """`owner/name`: GITHUB_REPOSITORY in a job, else the remote of the folder."""
    if os.environ.get("GITHUB_REPOSITORY"):
        return os.environ["GITHUB_REPOSITORY"]
    return gh_lines("repos/{owner}/{repo}", "-q", ".full_name")[0]


def incidents(root, since, until):
    """(opened in the period, median minutes to done) of the problem reports of the
    work records; (None, None) without records."""
    if not (Path(root) / "work").is_dir():
        return None, None
    import metrics_report

    _, reports, _ = metrics_report.report(Path(root), since, until)
    return len(reports), median(
        [r["recovery_minutes"] for r in reports if r["recovery_minutes"] is not None]
    )


# ---- The report --------------------------------------------------------------------


def render(table, since, until, opened, recovery):
    def cell(value):
        return "" if value is None else str(value)

    lines = [
        "# The four DORA measures",
        "",
        (
            "Generated by `mise run metrics:report-dora -- --write`; do not edit by hand. "
            f"Definition version {DEFINITION_VERSION}. Period {since} to {until} (UTC, ISO weeks); "
            "the last week may be partial. An empty cell is no data, never zero."
        ),
        "",
        (
            "| Week | Deployments | Lead time (min, median) | Change failure rate "
            "| Time to restore (min, median) | Failures not yet restored |"
        ),
        "| --- | --- | --- | --- | --- | --- |",
    ]
    for week, row in table.items():
        lines.append(
            f"| {week} | {row['deployment_frequency']} "
            f"| {cell(row['change_lead_time_minutes'])} | {cell(row['change_failure_rate'])} "
            f"| {cell(row['time_to_restore_minutes'])} | {row['open_failures']} |"
        )
    lines += [
        "",
        (
            f"Incident records (problem reports) opened in the period: {cell(opened)}; "
            f"median minutes to done: {cell(recovery)}."
        ),
        "",
        "## What each measure reads",
        "",
        "- Deployment: a successful completed run on `main` of "
        + ", ".join(f"`{w}`" for w in DEPLOY_WORKFLOWS)
        + ". A run that found nothing to apply still counts; a cancelled or skipped run does not.",
        (
            "- Lead time: from the first commit of a merged pull request to its merge "
            "into `main`; the deploy after the merge is not added."
        ),
        "- Change failure rate: failed over completed deployments of the week of the run.",
        (
            "- Time to restore: from a failed deployment to the next successful run of "
            "the same workflow; the week is the one of the failure."
        ),
        "- No threshold is stated: the founder sets it.",
        "",
    ]
    return "\n".join(lines)


def day_of(text, default):
    try:
        return date.fromisoformat(text) if text else default
    except ValueError:
        sys.exit(f"dora_report: {text!r} is not a date yyyy-mm-dd")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--since", help=f"yyyy-mm-dd, default {DEFAULT_SINCE}")
    parser.add_argument("--until", help="yyyy-mm-dd, default today (UTC)")
    parser.add_argument("--write", help="the file to write the report to")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    since = day_of(args.since, date.fromisoformat(DEFAULT_SINCE))
    until = day_of(args.until, datetime.now(UTC).date())
    if until < since:
        sys.exit("dora_report: --until is before --since")
    repo = repository()
    try:
        runs, pulls = fetch_runs(repo, since), fetch_pulls(repo)
    except RuntimeError as fault:
        sys.exit(f"dora_report: {fault}")
    table = weekly(runs, pulls, since, until)
    opened, recovery = incidents(args.root, since, until)
    text = (
        json.dumps({"weeks": table, "incidents_opened": opened}, indent=2) + "\n"
        if args.json
        else render(table, since, until, opened, recovery)
    )
    if args.write:
        Path(args.write).parent.mkdir(parents=True, exist_ok=True)
        Path(args.write).write_text(text)
    else:
        print(text, end="")


if __name__ == "__main__":
    main()
