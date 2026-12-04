"""The measures of the way of working, generated from the work records and the git history
(requirement `metricsAreGeneratedFromRecordsAndHistory` and the seven that follow it).

  metrics_report.py [--root DIR] [--since YYYY-MM-DD] [--until YYYY-MM-DD] [--json]
  metrics_report.py [--root DIR] --series FILE [--today YYYY-MM-DD]
  metrics_report.py [--root DIR] --series FILE --security FILE.json [--today YYYY-MM-DD]
  metrics_report.py [--root DIR] --check-series FILE

Each measure follows the measurement information model of ISO/IEC/IEEE 15939 (annex A):
an information need, answered by an indicator with its decision criterion, which is a
derived measure given by a function of base measures, each with its method and scale. The
model of each measure is written in its requirement; here is what each reads, and only
from timestamps and fields already in git and in the records. The delivery measures carry
the names of DORA.

  deployment frequency       first-parent commits of HEAD (the merges into the main line)
                             dated in the period, and their number per week
  change lead time           minutes from the commit that added a work record to the commit
                             at which its state last became `done`; only for a done record
  change failure rate        done work items that a problem report links, over the done
                             work items; the escaped defects are the reports counted
  failed deployment recovery minutes from the commit that added a problem report to the
  time                       commit at which its state last became `done`
  rework rate                done work items reopened (a change of state from `done` to
                             another) or re-judged (a verdict after the first), over the
                             done work items
  rejected verdicts          Log entries `- <time> verdict rejected by <agent> / <instance>
                             (<model>)`, and their share of all verdicts
  cost per work item         the tokens and the seconds in the fenced block ```lot-close
                             of the body (references/templates/lot-close-comment.md),
                             summed over the agents; no block, or one that is not well
                             formed, is no cost, never zero

A work item is in the period by the day it was opened.

The series (`--series FILE`, the file of the repository, by convention `metrics/series.csv`)
is an append-only time series in git: one line per week per measure,
`week,measure,value,threshold,definition_version`, written for the last complete ISO week
before today and never for a week and a measure that are already there. The threshold is
empty until the founder sets one; the definition version is DEFINITION_VERSION, raised when
a definition of a measure changes. `--check-series FILE` fails when the history of the file
in git ever deleted or changed a line. `--security FILE.json` adds the security measures of the
week to the lines written, read from a file that the caller makes from the platform's alerts and the
lock files (SECURITY_MEASURES: the open vulnerabilities of each severity, the median days to patch,
the libyear); without it the series holds none of them, and a missing value is never written as zero.
Standard library only; nothing is
written and no target value is stated.
"""

import argparse
import itertools
import json
import os
import re
import statistics
import subprocess
import sys
from datetime import date, datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "work"), str(HERE.parent / "lots")]

import lots_tool
import work_tool

VERDICT = re.compile(
    r"^- \S+ verdict (accepted|rejected) by [a-z0-9]+(-[a-z0-9]+)* / \S+ \([a-z0-9.-]+\)\s*$"
)
DEFINITION_VERSION = "1"
SERIES_HEADER = "week,measure,value,threshold,definition_version"
# The measures of the series: its name, and where the summary holds the value.
SERIES_MEASURES = (
    ("deployment_frequency", "deployments"),
    ("change_lead_time_minutes", "median_change_lead_minutes"),
    ("change_failure_rate", "change_failure_rate"),
    (
        "failed_deployment_recovery_time_minutes",
        "median_failed_deployment_recovery_minutes",
    ),
    ("rework_rate", "rework_rate"),
    ("rejected_verdict_rate", "rejected_verdict_rate"),
    ("tokens", "tokens"),
    ("seconds", "seconds"),
)
# The security measures: the name in the series, and the key the input file holds it under. They are
# read from a file, never computed here: the alerts and the registries are the platform's.
SECURITY_MEASURES = (
    ("open_vulnerabilities_critical", "critical"),
    ("open_vulnerabilities_high", "high"),
    ("open_vulnerabilities_medium", "medium"),
    ("open_vulnerabilities_low", "low"),
    ("median_days_to_patch", "median_days_to_patch"),
    ("libyear", "libyear"),
)
DAY = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def moment(text):
    """The datetime of an ISO 8601 text, or None."""
    try:
        return datetime.fromisoformat(text)
    except TypeError, ValueError:
        return None


def state_in(text):
    """The state in the front matter of a record's text, or None."""
    parsed = work_tool.parse(text) if text is not None else None
    return parsed[0].get("state") if parsed else None


def lead_minutes(history):
    """Minutes from the first commit of the record to the commit at which its state last
    became `done`, from `history`, [(iso time, state)] oldest first; None unless the
    record is done at the end of its history."""
    if not history or history[-1][1] != "done":
        return None
    entered = len(history) - 1
    while entered > 0 and history[entered - 1][1] == "done":
        entered -= 1
    opened, done = moment(history[0][0]), moment(history[entered][0])
    if opened is None or done is None or done < opened:
        return None
    return round((done - opened).total_seconds() / 60)


def reopenings(history):
    """The changes of state from `done` to another state."""
    return sum(
        1
        for (_, before), (_, after) in itertools.pairwise(history)
        if before == "done" and after != "done"
    )


def verdicts(body):
    """The verdicts of the Log, in order: 'accepted' or 'rejected'."""
    log = ("\n" + body).partition("\n## Log")[2]
    return [m[1] for line in log.splitlines() if (m := VERDICT.match(line))]


def rework(history, body):
    """Reopenings plus re-judgements: the verdicts after the first."""
    return reopenings(history) + max(0, len(verdicts(body)) - 1)


def rejected(body):
    return verdicts(body).count("rejected")


def links_name(link, stem):
    """A link names the record when its last path segment is the record's file."""
    return isinstance(link, str) and link.split("#")[0].rsplit("/", 1)[-1] in (
        stem,
        f"{stem}.md",
    )


def escaped_defects(records):
    """{stem: problem reports that link it} for each record that is done. `records` is
    [(stem, fields)]."""
    done = {stem for stem, fields in records if fields.get("state") == "done"}
    found = dict.fromkeys(done, 0)
    for stem, fields in records:
        if fields.get("type") != "problem-report":
            continue
        links = fields.get("links") or []
        for item in done:
            if any(links_name(link, item) for link in links):
                found[item] += 1
    return found


def cost(body):
    """{tokens, seconds} summed over the agents of the lot-close block of the body, or
    None when it has none or is not well formed."""
    if lots_tool.close_comment_faults(body):
        return None
    block = lots_tool.BLOCK.search(body)[1]
    totals = {"tokens": 0, "seconds": 0}
    for line in block.splitlines():
        key, _, value = line.partition(": ")
        kind = key.split("_", 1)[0]
        if kind in totals:
            totals[kind] += int(value)
    return totals


def in_period(opened, since, until):
    day = date.fromisoformat(opened)
    return (since is None or day >= since) and (until is None or day <= until)


def measures(stem, fields, body, history, escaped):
    return {
        "record": stem,
        "state": fields.get("state"),
        "lead_minutes": lead_minutes(history),
        "rework": rework(history, body),
        "verdicts": len(verdicts(body)),
        "rejected_verdicts": rejected(body),
        "escaped_defects": escaped,
        "cost": cost(body),
    }


def rate(part, whole):
    return round(part / whole, 3) if whole else None


def median(values):
    return round(statistics.median(values)) if values else None


def summary(rows, reports, times, since=None, until=None):
    """The derived measures over the rows of the work items, the rows of the problem
    reports ([{record, recovery_minutes}]) and `times`, the ISO times of the deployments
    in the period."""
    done = [r for r in rows if r["state"] == "done"]
    costs = [r["cost"] for r in rows if r["cost"] is not None]
    verdict_count = sum(r["verdicts"] for r in rows)
    rejected_count = sum(r["rejected_verdicts"] for r in rows)
    return {
        "work_items": len(rows),
        "done": len(done),
        "deployments": len(times),
        "deployments_per_week": per_week(times, since, until),
        "median_change_lead_minutes": median(
            [r["lead_minutes"] for r in rows if r["lead_minutes"] is not None]
        ),
        "escaped_defects": sum(r["escaped_defects"] for r in rows),
        "change_failure_rate": rate(
            sum(1 for r in done if r["escaped_defects"]), len(done)
        ),
        "median_failed_deployment_recovery_minutes": median(
            [
                r["recovery_minutes"]
                for r in reports
                if r["recovery_minutes"] is not None
            ]
        ),
        "rework_rate": rate(sum(1 for r in done if r["rework"]), len(done)),
        "verdicts": verdict_count,
        "rejected_verdicts": rejected_count,
        "rejected_verdict_rate": rate(rejected_count, verdict_count),
        "items_with_cost": len(costs),
        "tokens": sum(c["tokens"] for c in costs),
        "seconds": sum(c["seconds"] for c in costs),
    }


def per_week(times, since=None, until=None):
    """Deployments per week over the period: the span between `since` and `until`, or
    between the first and the last deployment, and never less than one week."""
    moments = sorted(m for m in map(moment, times) if m)
    if not moments:
        return None
    first = since or moments[0].date()
    last = until or moments[-1].date()
    weeks = max(1.0, ((last - first).days + 1) / 7)
    return round(len(moments) / weeks, 2)


def render(rows, totals):
    def cell(value):
        return "n/a" if value is None else str(value)

    lines = [
        "record | state | lead min | rework | rejected | escaped | tokens | seconds"
    ]
    for r in rows:
        c = r["cost"] or {}
        lines.append(
            " | ".join(
                cell(v)
                for v in (
                    r["record"],
                    r["state"],
                    r["lead_minutes"],
                    r["rework"],
                    r["rejected_verdicts"],
                    r["escaped_defects"],
                    c.get("tokens"),
                    c.get("seconds"),
                )
            )
        )
    lines += ["", "summary"]
    lines += [f"{key}: {cell(value)}" for key, value in totals.items()]
    return "\n".join(lines) + "\n"


# ---- The history -------------------------------------------------------------------


def git(root, *args):
    result = subprocess.run(
        ["git", "-C", str(root), *args], check=False, capture_output=True, text=True
    )
    return result.stdout if result.returncode == 0 else None


def history_of(root, stem):
    """[(iso time, state)] of the commits that touched work/<stem>.md, oldest first; the
    state is None where the file is absent. Empty without git or without a commit."""
    path = f"work/{stem}.md"
    listing = git(root, "log", "--reverse", "--format=%H %aI", "--", path)
    history = []
    for line in (listing or "").splitlines():
        sha, _, when = line.partition(" ")
        history.append((when, state_in(git(root, "show", f"{sha}:{path}"))))
    return history


# ---- The report --------------------------------------------------------------------


def deployment_times(root, since, until):
    """The ISO times of the first-parent commits of HEAD in the period."""
    listing = git(root, "log", "--first-parent", "--format=%aI") or ""
    return [line for line in listing.splitlines() if in_period(line[:10], since, until)]


def report(root, since=None, until=None):
    """(work item rows, problem report rows, summary) of the records of `root`."""
    records = []
    for stem, text in work_tool.read_records(root):
        parsed = work_tool.parse(text)
        if parsed:
            records.append((stem, parsed[0], parsed[1]))
    escaped = escaped_defects([(s, f) for s, f, _ in records])
    rows, reports = [], []
    for stem, fields, body in records:
        opened = str(fields.get("created") or "")
        kind = fields.get("type")
        if kind not in ("work-item", "problem-report") or not DAY.match(opened):
            continue
        if not in_period(opened, since, until):
            continue
        history = history_of(root, stem)
        if kind == "problem-report":
            reports.append(
                {
                    "record": stem,
                    "recovery_minutes": lead_minutes(history),
                    "cost": cost(body),
                }
            )
        else:
            rows.append(measures(stem, fields, body, history, escaped.get(stem, 0)))
    times = deployment_times(root, since, until)
    return rows, reports, summary(rows, reports, times, since, until)


def last_complete_week(today):
    """(label, monday, sunday) of the ISO week before the one of `today`."""
    monday = today - timedelta(days=today.weekday() + 7)
    year, number, _ = monday.isocalendar()
    return f"{year}-W{number:02d}", monday, monday + timedelta(days=6)


def security_totals(text):
    """The security measures of a week from the text of the input file, by the key of each; a
    value that is absent is None, and one that is not a non-negative number is a fault."""
    document = json.loads(text)
    if not isinstance(document, dict):
        raise TypeError("the security file is not an object")
    found = {}
    for _, key in SECURITY_MEASURES:
        value = document.get(key)
        if value is not None and (
            isinstance(value, bool) or not isinstance(value, (int, float)) or value < 0
        ):
            raise ValueError(f"{key} is not a non-negative number")
        found[key] = value
    return found


def series_lines(existing, week, totals, measures=SERIES_MEASURES):
    """The lines to append for `week` given the text of the file so far: the header when
    the file is empty, then each measure of the week that the file does not hold."""
    held = {tuple(line.split(",")[:2]) for line in existing.splitlines()}
    lines = [SERIES_HEADER] if not existing.strip() else []
    for name, key in measures:
        if (week, name) in held:
            continue
        value = "" if totals[key] is None else totals[key]
        lines.append(f"{week},{name},{value},,{DEFINITION_VERSION}")
    return lines


def append_series(root, path, today, security=None):
    """Append the last complete week to the file; returns the lines written. `security` is the
    text of the security file, whose measures are written beside the others."""
    week, monday, sunday = last_complete_week(today)
    _, _, totals = report(root, monday, sunday)
    file = Path(root) / path
    existing = file.read_text() if file.is_file() else ""
    measures = SERIES_MEASURES
    if security is not None:
        totals = {**totals, **security_totals(security)}
        measures = SERIES_MEASURES + SECURITY_MEASURES
    lines = series_lines(existing, week, totals, measures)
    if lines:
        file.parent.mkdir(parents=True, exist_ok=True)
        prefix = "" if not existing or existing.endswith("\n") else "\n"
        with file.open("a") as out:
            out.write(prefix + "\n".join(lines) + "\n")
    return lines


def deletions(numstat):
    """The commits of `git log --numstat --format=@%H -- FILE` that deleted lines of the
    file: [(commit, lines deleted)]."""
    found, commit = [], None
    for line in numstat.splitlines():
        if line.startswith("@"):
            commit = line[1:]
        elif line.strip() and commit:
            removed = line.split("\t")[1]
            if removed not in ("0", "-"):
                found.append((commit, removed))
    return found


def series_faults(root, path):
    """The commits of the history of the file that deleted or changed a line: the series
    is append-only."""
    listing = git(root, "log", "--numstat", "--format=@%H", "--", path)
    return [
        f"{path}: commit {commit[:12]} deleted or changed {removed} line(s); "
        "the series is append-only"
        for commit, removed in deletions(listing or "")
    ]


def day_of(value):
    try:
        return date.fromisoformat(value)
    except TypeError, ValueError:
        return None


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--since", help="yyyy-mm-dd, the first day opened")
    parser.add_argument("--until", help="yyyy-mm-dd, the last day opened")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--series", help="the file to append the last complete week to")
    parser.add_argument(
        "--security", help="the JSON file of the security measures of the week"
    )
    parser.add_argument("--check-series", help="the file whose history must only grow")
    parser.add_argument("--today", help="yyyy-mm-dd, for a test of the clock")
    args = parser.parse_args()
    since, until = day_of(args.since), day_of(args.until)
    if (args.since and since is None) or (args.until and until is None):
        parser.error("--since and --until are dates yyyy-mm-dd")
    root = Path(args.root).resolve()
    if args.check_series:
        faults = series_faults(root, args.check_series)
        for fault in faults:
            print(f"metrics:series-check: {fault}", file=sys.stderr)
        sys.exit(1 if faults else 0)
    if not (root / "work").is_dir():
        print(f"metrics:report: {root} has no work/", file=sys.stderr)
        sys.exit(1)
    if args.series:
        today = day_of(args.today) if args.today else date.today()
        if today is None:
            parser.error("--today is a date yyyy-mm-dd")
        security = None
        if args.security:
            try:
                security = Path(args.security).read_text()
                security_totals(security)
            except (OSError, TypeError, ValueError) as fault:
                print(f"metrics:series: {args.security}: {fault}", file=sys.stderr)
                sys.exit(1)
        for line in append_series(root, args.series, today, security):
            print(line)
        return
    rows, reports, totals = report(root, since, until)
    if args.json:
        print(
            json.dumps(
                {"records": rows, "problem_reports": reports, "summary": totals},
                indent=2,
            )
        )
    else:
        print(render(rows, totals), end="")


if __name__ == "__main__":
    main()
