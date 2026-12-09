"""The weekly readiness report (skills/keeping-readiness/SKILL.md).

  readiness_report.py [--root DIR] [--write] [--today YYYY-MM-DD] [--offline]

Gathers per component what may only fall, compares it with the report committed last
(`readiness/latest.json`) and says which blocker triggers hold. Output is counts only: the
repository is public, so no secret, no value and no plan detail is ever written. Without
`--write` it prints the Markdown; with it, it also writes `readiness/latest.json` and
`readiness/latest.md` and opens or updates the one work record of the report. Reads the platform
only through `gh` and the Scorecard API; every decision is a function of what it is given, and
the clock and the readers are parameters. Standard library only.
"""

import argparse
import json
import re
import subprocess
import sys
import tomllib
import urllib.request
from collections import defaultdict
from datetime import UTC, date, datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
for sibling in ("branches", "ci"):
    sys.path.insert(0, str(HERE.parent / sibling))

import branches_check
import critical_path

RED_DAYS = 2
RECENT_DAYS = 7
SCORECARD_API = "https://api.securityscorecards.dev/projects/github.com/"
LIST_FILES = {
    "pending.toml": "pending",
    "unframed.toml": "unframed",
    "inspections-pending.toml": "inspections-pending",
    "flaky.toml": "flaky",
    "gaps.toml": "gaps",
}
# A scheduled workflow whose last run failing is a blocker at once, without the two days.
IMMEDIATE = {"Backup": "restore-drill-failed"}
SEVERITY = {
    "scheduled-failures": "major",
    "old-branches": "major",
    "dead-links": "major",
}
LEVELS = ("blocker", "major", "minor")
STATE_DIR = "readiness"
RECORD_SOURCE = "readiness-report"


def severity(key):
    """A count that grew is a blocker; otherwise a gap of the runs, branches and links is major
    and the rest, which are lists to work down and checklists to answer, is minor."""
    return SEVERITY.get(key.split("/")[0], "minor")


def component_of(path, roots):
    """The longest folder of `roots` that holds `path`, else `repository`."""
    best = ""
    for root in roots:
        if (path == root or path.startswith(root + "/")) and len(root) > len(best):
            best = root
    return best or "repository"


def config_roots(root):
    text = tomllib.loads((Path(root) / "mise.toml").read_text())
    return list(text.get("monorepo", {}).get("config_roots", []))


# ---- sources -----------------------------------------------------------------------


def count_list_file(text):
    """The entries of a shrink-only list: every top-level array and every array of tables."""
    return sum(len(v) for v in tomllib.loads(text).values() if isinstance(v, list))


def shrink_lists(files, roots):
    """{component: {list name: entries}} from {path: text} of the list files found in the tree."""
    out = defaultdict(dict)
    for path, text in sorted(files.items()):
        name = LIST_FILES.get(path.rsplit("/", 1)[-1])
        if name is None:
            continue
        out[component_of(path, roots)][f"{name}"] = out[component_of(path, roots)].get(
            name, 0
        ) + count_list_file(text)
    return dict(out)


REQUIREMENT = re.compile(r"^\s*requirement\s+(?!def\b)(\w+)\s*\{", re.MULTILINE)
SATISFY = re.compile(r"^\s*satisfy\s+(\w+)\s+by\b", re.MULTILINE)


def unsatisfied_requirements(files, roots):
    """{component: n} of requirements of `.sysml` files that no `satisfy` statement names."""
    out = defaultdict(int)
    for path, text in files.items():
        if not path.endswith(".sysml"):
            continue
        satisfied = set(SATISFY.findall(text))
        out[component_of(path, roots)] += sum(
            1 for name in REQUIREMENT.findall(text) if name not in satisfied
        )
    return {k: v for k, v in out.items() if v}


def scheduled_failures(runs, now, red_days=RED_DAYS, recent_days=RECENT_DAYS):
    """From the scheduled runs of the platform ({workflowName, conclusion, createdAt}):
    the failed runs of the last days, the workflows red for more than `red_days`, and the
    workflows whose last run is one that must never fail."""
    by_workflow = defaultdict(list)
    for run in runs:
        by_workflow[run["workflowName"]].append(run)
    failed_recent = 0
    red = []
    immediate = []
    for name, items in sorted(by_workflow.items()):
        items.sort(key=lambda r: r["createdAt"], reverse=True)
        failed_recent += sum(
            1
            for r in items
            if r["conclusion"] == "failure"
            and now - parse_time(r["createdAt"]) <= timedelta(days=recent_days)
        )
        streak = []
        for run in items:
            if run["conclusion"] == "failure":
                streak.append(run)
            elif run["conclusion"] == "success":
                break
        if streak:
            since = parse_time(streak[-1]["createdAt"])
            if now - since > timedelta(days=red_days):
                red.append(name)
            if name in IMMEDIATE and items[0]["conclusion"] == "failure":
                immediate.append(name)
    return {"failed-recent": failed_recent, "red": red, "immediate": immediate}


def parse_time(text):
    return datetime.fromisoformat(text)


def old_branches(branches, today):
    """The count of work branches over their limit, by the check that reports them."""
    return len(branches_check.branch_faults(branches, today))


LYCHEE_ERRORS = re.compile(r"(?i)\berrors?\b\D*(\d+)")


def dead_links(output):
    """Errors in the summary of the link checker, None when it did not run."""
    if output is None:
        return None
    for line in reversed(output.splitlines()):
        found = LYCHEE_ERRORS.search(line)
        if found:
            return int(found.group(1))
    return 0


def scorecard_gaps(scorecard, exceptions):
    """Checks of the Scorecard below 10 (a check it cannot apply scores -1) that carry no
    declared exception; None when the Scorecard was not read. The score is information."""
    if scorecard is None:
        return None
    gaps = [
        c["name"]
        for c in scorecard.get("checks", [])
        if 0 <= c.get("score", -1) < 10 and c["name"] not in exceptions
    ]
    return {"gaps": len(gaps), "score": scorecard.get("score")}


def read_checklists(directory):
    """{framework id: {"name", "items": [...]}} from the TOML files of the checklist folder."""
    out = {}
    for path in sorted(Path(directory).glob("*.toml")):
        data = tomllib.loads(path.read_text())
        out[data["framework"]["id"]] = {
            "name": data["framework"]["name"],
            "items": data.get("item", []),
        }
    return out


def task_names(root):
    """The names of the tasks of the monorepo: those of every mise.toml and the executable
    files under a `mise-tasks` folder, named by their path."""
    names = set()
    root = Path(root)
    for config in root.rglob("mise.toml"):
        if {"node_modules", ".cache", "third_party", ".claude", ".worktrees"} & set(
            config.relative_to(root).parts
        ):
            continue
        names |= set(tomllib.loads(config.read_text()).get("tasks", {}))
    for path in root.rglob("mise-tasks/*/*"):
        if (
            path.is_file()
            and not path.suffix
            and "third_party" not in path.relative_to(root).parts
        ):
            names.add(f"{path.parent.name}:{path.name}")
    return names


def item_met(item, root, tasks, scorecard):
    """(met, excepted): an exception is a declared reason and counts as met, apart."""
    if item.get("exception"):
        return True, True
    kind, _, name = item["verify"].partition(":")
    if kind == "auto":
        return name in tasks, False
    if kind == "scorecard":
        found = {
            c["name"]: c.get("score", -1) for c in (scorecard or {}).get("checks", [])
        }
        return found.get(name, 0) in (10, -1) and name in found, False
    evidence = item.get("evidence")
    return bool(evidence) and (Path(root) / evidence).exists(), False


def checklist_counts(checklists, root, tasks, scorecard):
    """{framework: {total, unmet, excepted}}; an unanswered item is unmet."""
    out = {}
    for fid, framework in sorted(checklists.items()):
        unmet = excepted = 0
        for item in framework["items"]:
            met, by_exception = item_met(item, root, tasks, scorecard)
            unmet += not met
            excepted += by_exception
        out[fid] = {
            "total": len(framework["items"]),
            "unmet": unmet,
            "excepted": excepted,
        }
    return out


# ---- the report and its comparison -------------------------------------------------


def build_report(
    today,
    lists,
    unsatisfied,
    schedule,
    branches,
    links,
    scorecard,
    checklists,
    critical,
    secrets,
):
    """The counts of the day, as a dict that is written as JSON as it is."""
    return {
        "date": today.isoformat(),
        "lists": lists,
        "unsatisfied-requirements": unsatisfied,
        "scheduled-failures": None
        if schedule is None
        else {
            "failed-recent": schedule["failed-recent"],
            "red-over-limit": len(schedule["red"]),
        },
        "old-branches": branches,
        "dead-links": links,
        "scorecard": scorecard,
        "checklists": checklists,
        "signals": {
            "scheduled-red": [] if schedule is None else schedule["red"],
            "immediate": [] if schedule is None else schedule["immediate"],
            "commit-moment-over-budget": critical,
            "secret-finding": secrets,
        },
    }


def flatten(report):
    """The counts that may only fall, each under a stable key; a source not read is absent."""
    out = {}
    for component, lists in report["lists"].items():
        for name, n in lists.items():
            out[f"list/{component}/{name}"] = n
    for component, n in report["unsatisfied-requirements"].items():
        out[f"unsatisfied-requirements/{component}"] = n
    if report["scheduled-failures"] is not None:
        out["scheduled-failures/failed-recent"] = report["scheduled-failures"][
            "failed-recent"
        ]
        out["scheduled-failures/red-over-limit"] = report["scheduled-failures"][
            "red-over-limit"
        ]
    for key in ("old-branches", "dead-links"):
        if report[key] is not None:
            out[key] = report[key]
    if report["scorecard"] is not None:
        out["scorecard/gaps"] = report["scorecard"]["gaps"]
    for fid, c in report["checklists"].items():
        out[f"checklist/{fid}"] = c["unmet"]
    return out


def grown_counts(previous, report):
    """The keys whose count is above the committed report's. A framework that gained items
    is not charged for them: its unmet count is reduced by the items added."""
    if previous is None:
        return []
    before = flatten(previous)
    after = flatten(report)
    grown = []
    for key, now in sorted(after.items()):
        if key not in before:
            continue
        allowance = 0
        if key.startswith("checklist/"):
            fid = key.split("/", 1)[1]
            old = previous["checklists"].get(fid)
            if old is not None:
                allowance = max(0, report["checklists"][fid]["total"] - old["total"])
        if now - allowance > before[key]:
            grown.append({"count": key, "before": before[key], "now": now})
    return grown


def blockers(report, previous):
    """Each trigger that holds, with a detail made of names and numbers only."""
    found = []
    signals = report["signals"]
    for name in signals["scheduled-red"]:
        found.append({"trigger": "scheduled-run-red-over-two-days", "detail": name})
    for name in signals["immediate"]:
        found.append({"trigger": IMMEDIATE[name], "detail": name})
    if signals["commit-moment-over-budget"]:
        found.append(
            {
                "trigger": "commit-moment-over-budget",
                "detail": f"above {critical_path.BUDGET_SECONDS} s",
            }
        )
    for grown in grown_counts(previous, report):
        found.append(
            {
                "trigger": "shrink-only-count-grew",
                "detail": f"{grown['count']} {grown['before']} to {grown['now']}",
            }
        )
    if signals["secret-finding"]:
        found.append({"trigger": "secret-finding", "detail": "the secret scan failed"})
    return found


def render_markdown(report, found):
    """Counts only. A table per source, then the blockers and the state of the freeze."""
    lines = [
        "<!-- Generated by mise run readiness:report; never edit by hand. -->",
        f"# Readiness report of {report['date']}",
        "",
        (
            f"Freeze: {'ON, stabilisation only' if found else 'off'}. "
            f"Blockers open: {len(found)}."
        ),
        "",
        "## Blockers",
        "",
    ]
    lines += [f"- {b['trigger']}: {b['detail']}" for b in found] or ["- none"]
    lines += [
        "",
        "## Counts that may only fall",
        "",
        "| Count | Severity | Now |",
        "| --- | --- | --- |",
    ]
    for key, n in flatten(report).items():
        lines.append(f"| {key} | {severity(key)} | {n} |")
    lines += [
        "",
        "## Frameworks",
        "",
        "| Framework | Items | Unmet | By exception |",
        "| --- | --- | --- | --- |",
    ]
    for fid, c in report["checklists"].items():
        lines.append(f"| {fid} | {c['total']} | {c['unmet']} | {c['excepted']} |")
    if report["scorecard"] is not None:
        lines += [
            "",
            f"Scorecard score (information, never a target): {report['scorecard']['score']}.",
        ]
    not_read = [
        k
        for k in ("scheduled-failures", "old-branches", "dead-links", "scorecard")
        if report[k] is None
    ]
    if not_read:
        lines += ["", "Not read this time: " + ", ".join(not_read) + "."]
    return "\n".join(lines) + "\n"


# ---- readers of the outside ---------------------------------------------------------


def run_text(command, cwd):
    try:
        done = subprocess.run(
            command, cwd=cwd, capture_output=True, text=True, check=False
        )
    except OSError:
        return None, None
    return done.returncode, done.stdout + done.stderr


def read_scheduled_runs(cwd):
    code, out = run_text(
        ["gh", "run", "list", "--event", "schedule", "--limit", "300",
         "--json", "workflowName,conclusion,createdAt"],
        cwd,
    )  # fmt: skip
    return json.loads(out) if code == 0 else None


def read_scorecard(repository):
    try:
        with urllib.request.urlopen(SCORECARD_API + repository, timeout=30) as response:
            return json.load(response)
    except OSError, ValueError:
        return None


def tracked_texts(root):
    done = subprocess.run(
        ["git", "-C", str(root), "ls-files", "-z"],
        capture_output=True,
        text=True,
        check=True,
    )
    wanted = tuple(LIST_FILES) + (".sysml",)
    files = {}
    for name in done.stdout.split("\0"):
        if name and name.endswith(wanted) and "third_party/" not in name:
            path = Path(root) / name
            if path.is_file():
                files[name] = path.read_text()
    return files


def gather(root, today, offline=False):
    root = Path(root)
    roots = config_roots(root)
    now = datetime.combine(today, datetime.max.time(), tzinfo=UTC)
    files = tracked_texts(root)
    checklists = read_checklists(root / "shared/standards/readiness")
    repository = "cocreiamo/cocreiamo"
    scorecard = None if offline else read_scorecard(repository)
    runs = None if offline else read_scheduled_runs(root)
    schedule = None if runs is None else scheduled_failures(runs, now)
    branches = branches_check.remote_branches(root)
    code, out = (
        (None, None) if offline else run_text(["mise", "run", "links:check"], root)
    )
    links = dead_links(out) if code is not None else None
    secret_code, _ = (
        (None, None)
        if offline
        else run_text([str(root / "shared/mise-tasks/secrets/check"), "."], root)
    )
    critical = False
    if not offline:
        try:
            critical = bool(
                critical_path.path_faults(
                    critical_path.read_runs("ci.yml", "main", 10),
                    critical_path.BUDGET_SECONDS,
                )
            )
        except OSError, subprocess.CalledProcessError, ValueError:
            critical = False
    exceptions = {
        i["verify"].partition(":")[2]
        for f in checklists.values()
        for i in f["items"]
        if i.get("exception") and i["verify"].startswith("scorecard:")
    }
    return build_report(
        today,
        shrink_lists(files, roots),
        unsatisfied_requirements(files, roots),
        schedule,
        old_branches(branches, today),
        links,
        scorecard_gaps(scorecard, exceptions),
        checklist_counts(checklists, root, task_names(root), scorecard),
        critical,
        secret_code not in (None, 0),
    )


# ---- the files and the work record ---------------------------------------------------


def read_previous(root):
    path = Path(root) / "shared" / STATE_DIR / "latest.json"
    return json.loads(path.read_text()) if path.is_file() else None


def to_json(report):
    body = {"_generated": "Generated by mise run readiness:report; never edit by hand."}
    body.update(report)
    return json.dumps(body, indent=2, sort_keys=False) + "\n"


def work_record(today, found, markdown, existing=None):
    """The text of the one work record. An existing record keeps its created day, its id and
    its log, and gets a line and the new counts."""
    who = "platform / readiness-report (none)"
    line = f"- {today.isoformat()}, {who}: the weekly report, {len(found)} blocker(s)."
    log = (
        (existing or "").split("## Log", 1)[1].strip() + "\n"
        if existing and "## Log" in existing
        else ""
    )
    created = today.isoformat()
    if existing:
        match = re.search(r'^created: "(\d{4}-\d{2}-\d{2})"', existing, re.MULTILINE)
        created = match.group(1) if match else created
    counts = markdown.split("\n", 1)[1].replace("# ", "## ", 1)
    return (
        "---\n"
        "type: work-item\n"
        "state: open\n"
        "owner: platform\n"
        f"author: {who} from shared\n"
        f'created: "{created}"\n'
        f"priority: {'high' if found else 'normal'}\n"
        f"source: {RECORD_SOURCE}\n"
        "satisfies: none\n"
        'satisfies-reason: "a standing report: it gathers the counts of the gaps and satisfies no requirement by itself"\n'
        "outcome: record\n"
        "---\n\n"
        "# The weekly readiness report\n\n"
        "## Description\n\n"
        "One record, updated each week by the readiness workflow: every count that may only fall, "
        "the blockers that hold, and whether the freeze is on (skills/keeping-readiness/SKILL.md). "
        "Counts only. A gap leaves it when its count reaches zero.\n\n"
        f"{counts}\n"
        "## Log\n\n"
        f"{log}{line}\n"
    ).replace("\n\n\n", "\n\n")


def existing_record(root):
    for path in sorted((Path(root) / "work").glob("*.md")):
        text = path.read_text()
        if re.search(rf"^source: {RECORD_SOURCE}$", text, re.MULTILINE) and re.search(
            r"^state: (open|in-progress)$", text, re.MULTILINE
        ):
            return path, text
    return None, None


def write_all(root, today, report, found, markdown):
    root = Path(root)
    state = root / "shared" / STATE_DIR
    state.mkdir(parents=True, exist_ok=True)
    (state / "latest.json").write_text(to_json(report))
    (state / "latest.md").write_text(markdown)
    path, text = existing_record(root)
    if path is None:
        path = root / "work" / f"{today.isoformat()}-readiness-report.md"
    path.write_text(work_record(today, found, markdown, text))
    return path


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=".")
    parser.add_argument("--write", action="store_true")
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--today", default=None)
    parser.add_argument("--fail-on-blocker", action="store_true")
    args = parser.parse_args(argv)
    today = date.fromisoformat(args.today) if args.today else datetime.now(UTC).date()
    previous = read_previous(args.root)
    report = gather(args.root, today, args.offline)
    found = blockers(report, previous)
    markdown = render_markdown(report, found)
    print(markdown, end="")
    if args.write:
        print(
            f"written: {write_all(args.root, today, report, found, markdown)}",
            file=sys.stderr,
        )
    return 1 if found and args.fail_on_blocker else 0


if __name__ == "__main__":
    sys.exit(main())
