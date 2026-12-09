"""The monthly review of the processes and of the risks, prepared as a work record.

  monthly_review.py [--root DIR] [--today YYYY-MM-DD] [--dry-run]

Requirement theMonthlyReviewIsPreparedByAScheduledJob. It reads what the repository already
holds and writes one work record, `work/<today>-review-of-processes-and-risks-<yyyy-mm>.md`,
that the copilot brings to the founder in chat: the measures of the way of working, the open
risks, the open gaps and the work waiting, and the changes of the month (decisions, incidents
and problem reports). A month that already has a record (its `source` is `review:<yyyy-mm>`)
gets no second one. Standard library only; each part of the text is a function of its inputs.
"""

import argparse
import csv
import re
import sys
from datetime import UTC, datetime
from pathlib import Path

ARCHITECTURE = Path(__file__).resolve().parents[2]
SHARED = ARCHITECTURE.parent / "shared"
sys.path.insert(0, str(SHARED / "mise-tasks" / "work"))

import work_tool as wt

AUTHOR = "architecture / monthly-review (script)"
OPEN_STATES = ("open", "in-progress")
GAP = re.compile(r"\bgap\b", re.IGNORECASE)


def month_of(today):
    return str(today)[:7]


def source_of(month):
    return f"review:{month}"


def read_fields(text):
    parsed = wt.parse(text)
    return parsed[0] if parsed else {}


def latest_measures(rows, limit=7):
    """The most recent row of each measure of the series: [(measure, week, value)]."""
    last = {}
    for row in rows:
        last[row["measure"]] = (row["week"], row["value"])
    return [(m, w, v) for m, (w, v) in sorted(last.items())][:limit]


def measures_text(rows):
    latest = latest_measures(rows)
    if not latest:
        return "No measure is in the series yet."
    return "\n".join(f"- {m}: {v} (week {w})" for m, w, v in latest)


def open_risks(risks):
    """[(id, title)] of the risk records whose state is open; `risks` is [(stem, text)]."""
    found = []
    for stem, text in risks:
        fields = read_fields(text)
        if fields.get("state") == "open":
            found.append((stem, fields.get("title", stem)))
    return found


def work_summary(records):
    """([open gap records], count of open records, count of future records)."""
    gaps, opened, future = [], 0, 0
    for stem, text in records:
        fields = read_fields(text)
        state = fields.get("state")
        if state in OPEN_STATES:
            opened += 1
            if GAP.search(stem):
                gaps.append(stem)
        elif state == "future":
            future += 1
    return gaps, opened, future


def of_the_month(records, month, kinds):
    """The stems of the records created in `month` whose type is one of `kinds`."""
    found = []
    for stem, text in records:
        fields = read_fields(text)
        if (
            str(fields.get("created", "")).startswith(month)
            and fields.get("type") in kinds
        ):
            found.append(stem)
    return found


def decisions_of(names, month):
    return [n for n in names if n.startswith(month)]


def lines(items, empty):
    return "\n".join(f"- {i}" for i in items) if items else empty


def review_text(month, rows, risks, records, decisions):
    gaps, opened, future = work_summary(records)
    incidents = of_the_month(records, month, ("incident", "problem-report"))
    intro = (
        f"Review of the processes and of the risks for {month}, prepared from what the "
        "repository holds. The copilot brings it to the founder in chat; the founder "
        "judges, and what does not fit becomes a decision or a work item (risks/README.md)."
    )
    measures = "### Measures of the way of working\n\n" + measures_text(rows)
    risk_lines = lines([f"{s}: {t}" for s, t in risks], "No risk is open.")
    risk_part = f"### Open risks ({len(risks)})\n\n" + risk_lines
    work_part = (
        f"### Gaps and work waiting\n\n{opened} records are open or in progress and "
        f"{future} are future.\n\n" + lines(gaps, "No open record names a gap.")
    )
    changes = (
        "### Changes of the month\n\nDecisions:\n\n"
        + lines(decisions, "No decision was recorded.")
        + "\n\nIncidents and problem reports opened:\n\n"
        + lines(incidents, "None was opened.")
    )
    acceptance = (
        "Acceptance: the founder has read the review in chat, and the Review section of "
        "each risk it touches is dated."
    )
    return f"{intro}\n\n{measures}\n\n{risk_part}\n\n{work_part}\n\n{changes}\n\n{acceptance}"


def read_dir(directory):
    return [
        (p.stem, p.read_text())
        for p in sorted(Path(directory).glob("*.md"))
        if p.stem not in ("README", "INDEX")
    ]


def read_rows(path):
    path = Path(path)
    if not path.is_file():
        return []
    with path.open(newline="") as handle:
        return list(csv.DictReader(handle))


def already(records, month):
    wanted = source_of(month)
    return any(
        str(read_fields(text).get("source", "")) == wanted for _, text in records
    )


def record_for(today, rows, risks, records, decisions):
    """(stem, text) of the record to write, or None when the month has its record."""
    month = month_of(today)
    if already(records, month):
        return None
    title = f"Review of the processes and of the risks, {month}"
    text = wt.record_text(
        kind="work-item",
        owner="founder",
        author=AUTHOR,
        created=str(today),
        title=title,
        description=review_text(month, rows, risks, records, decisions),
        source=source_of(month),
        reason="the review is held in chat and judged by the founder; it changes no file",
        note="prepared by the monthly review job",
    )
    return f"{today}-{wt.title_slug(title)}", text


def run(root, today, dry_run=False):
    root = Path(root)
    architecture = root / "architecture"
    records = read_dir(root / "work")
    decisions = [stem for stem, _ in read_dir(architecture / "decisions")]
    made = record_for(
        today,
        read_rows(architecture / "metrics" / "series.csv"),
        open_risks(read_dir(architecture / "risks")),
        records,
        decisions_of(decisions, month_of(today)),
    )
    if made is None:
        print(f"review: {month_of(today)} already has its record")
        return 0
    stem, text = made
    if not dry_run:
        (root / "work" / f"{stem}.md").write_text(text)
    print(f"review: wrote work/{stem}.md")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=str(ARCHITECTURE.parent))
    parser.add_argument("--today", default=datetime.now(UTC).date().isoformat())
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    sys.exit(run(args.root, args.today, args.dry_run))


if __name__ == "__main__":
    main()
