"""Dates written in files become work items (requirements/due-dates-become-work-items.sysml).

  due_scan.py [--root DIR] [--config FILE] [--today YYYY-MM-DD] [--dry-run]

Reads what a repository has of the sources below and, for each thing due within its lead
time, writes one new record in `work/` unless a record of the same source exists already
(whatever its state: a closed record means that occurrence was dealt with). The source id
carries the due date, so a date that moves in its source is a new occurrence and a date that
does not move is never filed twice. Nothing is deleted or changed; it prints one line per
record written.

  deadlines      `deadlines.yaml`: a list of `what`, `expires`, `renew` (and `tenant`), the form
                 of the deadline register of the platform repository
  rotations      `rotations.yaml`: a list of `what`, `rotated`, `every`, `renew`; due `every`
                 after `rotated`
  dispensations  `strategy/dispensations.md`: a list item whose line holds `Ends: yyyy-mm-dd`;
                 the text before that field names the dispensation
  flaky          `tests/flaky.toml`: the `expires` of each entry
  configured-by-hand  `infrastructure/configured-by-hand.yaml` (set in `due.toml`): the
                 entries, in any section, that carry a `next_check`; due on that date, never
                 earlier (lead 0), as "check <entry>: still by hand? exit still valid?"
  work           a record with `due` that is overdue (a problem report), and a `future`
                 record with `due` that is within its lead time (to take up)
  when           a `future` record with a line `When: <stem>, ...` whose work items are all done

A dated source (not `work`, not `when`) is reminded once more, `reminder-days` (default 7)
before its date, when the record of the first filing is still open: a second record whose
source ends in `:<days>d`. A `deadlines.yaml` or `rotations.yaml` that holds no entry, or an
entry without a valid date, fails the scan before anything is written: a register that is
read as empty watches nothing.

`due.toml` (default, optional) sets `lead-days` (default 30), `owner` (default `platform`) and,
per source, a `[source]` table with `file`, `lead-days` and `enabled`. A source whose file is
absent is skipped. Standard library only; each decision is a function of its inputs.
"""

import argparse
import os
import re
import sys
import tomllib
from datetime import UTC, datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "work")]

import work_tool as wt

AUTHOR = "platform / due-scan (script)"
DEFAULT_LEAD = 30
DEFAULT_REMINDER = 7
DATED = ("deadline", "rotation", "dispensation", "flaky")
# Not in DATED: a hand-made entry is due on its day and is not reminded before it.
BY_HAND = "configured-by-hand"
FILES = {
    "deadlines": "deadlines.yaml",
    "rotations": "rotations.yaml",
    "dispensations": "strategy/dispensations.md",
    "flaky": "tests/flaky.toml",
    BY_HAND: "infrastructure/configured-by-hand.yaml",
}
SOURCES = (*FILES, "work", "when")
ENDS = re.compile(r"\bEnds: (\d{4}-\d{2}-\d{2})\b")
WHEN = re.compile(r"(?m)^When: (.+)$")
OPEN_STATES = ("open", "in-progress")


def slug_of(text):
    return wt.title_slug(text, limit=100)


class Due:
    """One thing that is due: where it comes from, when, and what to do."""

    def __init__(self, source, day, title, what, action, link=None, urgent=False):
        self.urgent = urgent
        self.source, self.day, self.title = source, day, title
        self.what, self.action, self.link = what, action, link


# ---- Reading the sources --------------------------------------------------------


def yaml_list(text):
    """The entries of a YAML list of flat mappings (`- key: value`, then `  key: value`),
    the only form of the registers; a value is plain or in single or double quotes."""
    entries = []
    for raw in text.splitlines():
        line = raw.split(" #", 1)[0] if " #" in raw else raw
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        dash = re.match(r"^( *)- ", line)
        if dash:
            entries.append({})
            line = dash[1] + "  " + line[len(dash[0]) :]
        found = re.match(r"^ +([A-Za-z0-9_-]+):\s*(.*)$", line)
        if found and entries:
            value = found[2].strip()
            if len(value) > 1 and value[0] == value[-1] and value[0] in "'\"":
                value = value[1:-1]
            entries[-1][found[1]] = value
    return entries


def deadlines_due(text, name="deadlines.yaml"):
    found = []
    for entry in yaml_list(text):
        day = wt.day_of(entry.get("expires"))
        what = entry.get("what")
        if day is None or not what:
            continue
        label = f"{what} ({entry['tenant']})" if entry.get("tenant") else what
        found.append(
            Due(
                f"deadline:{slug_of(label)}:{day}",
                day,
                f"Deal with the deadline: {label}",
                f"{label} expires on {day}.",
                entry.get("renew") or "No action is written in the register.",
                name,
            )
        )
    return found


def rotations_due(text, name="rotations.yaml"):
    found = []
    for entry in yaml_list(text):
        rotated = wt.day_of(entry.get("rotated"))
        what = entry.get("what")
        if not what or rotated is None or wt.parse_every(entry.get("every")) is None:
            continue
        day = wt.add_every(rotated, entry["every"])
        found.append(
            Due(
                f"rotation:{slug_of(what)}:{day}",
                day,
                f"Rotate the credential: {what}",
                f"{what} was rotated on {rotated} and is to be rotated every"
                f" {entry['every']}: next on {day}.",
                entry.get("renew") or "Rotate it, then record the new date.",
                name,
            )
        )
    return found


def dispensations_due(text, name="strategy/dispensations.md"):
    found = []
    for line in text.splitlines():
        item = re.match(r"^\s*[-*] (.*)$", line)
        ends = ENDS.search(line)
        day = wt.day_of(ends[1]) if ends else None
        if not item or day is None:
            continue
        label = re.sub(r"[*_`]", "", item[1][: ENDS.search(item[1]).start()])
        label = re.sub(r"\s+", " ", label).strip(" .;,-")
        if not label:
            continue
        found.append(
            Due(
                f"dispensation:{slug_of(label)}:{day}",
                day,
                f"End or renew the dispensation: {label}",
                f"The dispensation `{label}` ends on {day}.",
                "Fix what it excuses and remove it, or record a new decision that"
                " renews it with a new end date.",
                name,
            )
        )
    return found


def flaky_due(text, name="tests/flaky.toml"):
    found = []
    for entry in tomllib.loads(text).get("flaky", []):
        day = wt.day_of(entry.get("expires"))
        test = entry.get("test")
        if day is None or not test:
            continue
        found.append(
            Due(
                f"flaky:{slug_of(test)}:{day}",
                day,
                f"Fix or re-register the flaky test: {test}",
                f"The entry of `{test}` in the register of flaky tests expires on {day};"
                " after that the check fails.",
                "Fix the cause (work item "
                f"`{entry.get('work-item', 'unknown')}`) and remove the entry, or write a"
                " new entry with fresh evidence.",
                name,
            )
        )
    return found


def by_hand_due(text, name="infrastructure/configured-by-hand.yaml"):
    """An entry of the inventory of what is configured by hand whose `next_check` is a date.
    It is due on that day (the lead time of its source is 0): read back against the platform."""
    found = []
    for entry in yaml_list(text):
        day = wt.day_of(entry.get("next_check"))
        what = entry.get("what")
        if day is None or not what:
            continue
        found.append(
            Due(
                f"by-hand:{slug_of(what)}:{day}",
                day,
                f"Check {what}: still by hand? exit still valid?",
                f"The hand-made configuration `{what}` is to be read back against the"
                f" platform on {day} (next_check).",
                "Read it back against the platform: is it still by hand, is its exit still"
                " valid? Then write the new next_check, or adopt it by the code, or"
                " remove the entry.",
                name,
            )
        )
    return found


def work_due(records, today, lead):
    """The `due` of the records themselves: an open record that is overdue, and a future
    record whose date is within the lead time."""
    found = []
    for stem, text in records:
        parsed = wt.parse(text)
        if parsed is None:
            continue
        fields, body = parsed
        day = wt.day_of(str(fields.get("due")))
        if day is None:
            continue
        title = wt.title_of(stem, fields, body)
        state = fields.get("state")
        if state in OPEN_STATES and day < today:
            found.append(
                Due(
                    f"overdue:{stem}:{day}",
                    day,
                    f"Overdue: {title}",
                    f"The record `{stem}` was due on {day} and is {state}.",
                    "Do it, or change its due date, or drop it.",
                    f"work/{stem}.md",
                )
            )
        elif state == "future" and day <= today + timedelta(days=lead):
            found.append(
                Due(
                    f"due:{stem}:{day}",
                    day,
                    f"Take up: {title}",
                    f"The future record `{stem}` is due on {day}.",
                    "Open the record and plan it.",
                    f"work/{stem}.md",
                )
            )
    return found


def when_due(records, today):
    """A future record with `When: <stem>, ...` whose named work items are all done."""
    states = {}
    for stem, text in records:
        parsed = wt.parse(text)
        states[stem] = parsed[0].get("state") if parsed else None
    found = []
    for stem, text in records:
        parsed = wt.parse(text)
        if parsed is None or parsed[0].get("state") != "future":
            continue
        line = WHEN.search(parsed[1])
        named = [w.strip(" .`") for w in line[1].split(",")] if line else []
        named = [n for n in named if n in states]
        if named and all(states[n] == "done" for n in named):
            title = wt.title_of(stem, parsed[0], parsed[1])
            found.append(
                Due(
                    f"when:{stem}",
                    today,
                    f"Take up: {title}",
                    f"The future record `{stem}` waited for {', '.join(named)}, now done.",
                    "Open the record and plan it.",
                    f"work/{stem}.md",
                )
            )
    return found


# ---- The scan ---------------------------------------------------------------------


def settings(config, source):
    table = config.get(source, {})
    return {
        "enabled": table.get("enabled", True),
        "file": table.get("file", FILES.get(source)),
        "lead": int(
            table.get(
                "lead-days",
                0 if source == BY_HAND else config.get("lead-days", DEFAULT_LEAD),
            )
        ),
    }


# The port is a list of `Due`; each source of dates has one adapter that reads its file into
# that list. `reads` names the schema field(s) the adapter takes a date from, as
# (schema file of shared/schemas/, field); a dated field of a schema that no adapter reads
# is a deadline nobody watches (`unwatched_deadlines`). A source with no schema (a
# deadline in a rotation file, the front matter of a work record) reads nothing here.
ADAPTERS = {
    "deadlines": (deadlines_due, (("deadlines.schema.json", "expires"),)),
    "rotations": (rotations_due, ()),
    "dispensations": (dispensations_due, ()),
    "flaky": (flaky_due, ()),
    BY_HAND: (by_hand_due, (("configured-by-hand.schema.json", "next_check"),)),
}
DEADLINE_REF = "definitions.schema.json#/definitions/deadline"
DATE_FIELDS = ("next_check", "expires", "due")


def dated_fields(schema):
    """The names of the properties of a schema, at any depth, that hold a deadline: those
    that use the shared `deadline` definition or are named like a date to watch. (`renew`
    is the action to take, a text, not a date.)"""
    found = set()

    def walk(node):
        if isinstance(node, dict):
            for name, sub in (node.get("properties") or {}).items():
                if name in DATE_FIELDS or (
                    isinstance(sub, dict) and sub.get("$ref") == DEADLINE_REF
                ):
                    found.add(name)
            for value in node.values():
                walk(value)
        elif isinstance(node, list):
            for value in node:
                walk(value)

    walk(schema)
    return found


def unwatched_deadlines(schemas, adapters=ADAPTERS):
    """[(schema file, field)] of the deadlines of {file: schema} that no adapter reads."""
    read = {pair for _, reads in adapters.values() for pair in reads}
    return sorted(
        (name, field)
        for name, schema in schemas.items()
        for field in dated_fields(schema)
        if (name, field) not in read
    )


def collect(root, config, records, today):
    """[(Due, lead days)] of everything every enabled source holds, due or not yet."""
    out = []
    for source, (reader, _) in ADAPTERS.items():
        conf = settings(config, source)
        path = Path(root) / conf["file"]
        if conf["enabled"] and path.is_file():
            out += [(d, conf["lead"]) for d in reader(path.read_text(), conf["file"])]
    conf = settings(config, "work")
    if conf["enabled"]:
        out += [(d, conf["lead"]) for d in work_due(records, today, conf["lead"])]
    conf = settings(config, "when")
    if conf["enabled"]:
        out += [(d, conf["lead"]) for d in when_due(records, today)]
    return out


def register_faults(root, config):
    """What makes a register unreadable: no entry at all, or an entry without what or
    without a real date. A file that is absent or switched off is not a fault."""
    checks = {"deadlines": ("expires",), "rotations": ("rotated",)}
    faults = []
    for source, keys in checks.items():
        conf = settings(config, source)
        path = Path(root) / conf["file"]
        if not conf["enabled"] or not path.is_file():
            continue
        entries = yaml_list(path.read_text())
        if not entries:
            faults.append(
                f"{conf['file']}: no entry; a register read as empty watches nothing"
            )
        for number, entry in enumerate(entries, 1):
            if not entry.get("what"):
                faults.append(f"{conf['file']}: entry {number} has no `what`")
            for key in keys:
                if wt.day_of(entry.get(key)) is None:
                    faults.append(
                        f"{conf['file']}: entry {number} ({entry.get('what', '?')}):"
                        f" `{key}` is not a date yyyy-mm-dd"
                    )
    conf = settings(config, BY_HAND)
    path = Path(root) / conf["file"]
    if conf["enabled"] and path.is_file() and not by_hand_due(path.read_text()):
        faults.append(
            f"{conf['file']}: no entry with a `next_check` date; a register read as"
            " empty watches nothing"
        )
    return faults


def reminders(collected, taken_states, config, today):
    """[(Due, lead)] of the dated things whose first record is still open and whose date is
    within the reminder time: the same thing, filed again under a source ending `:<n>d`."""
    days = int(config.get("reminder-days", DEFAULT_REMINDER))
    out = []
    for due, _ in collected:
        if due.source.split(":")[0] not in DATED:
            continue
        if taken_states.get(due.source) not in OPEN_STATES:
            continue
        if not today <= due.day <= today + timedelta(days=days):
            continue
        out.append(
            (
                Due(
                    f"{due.source}:{days}d",
                    due.day,
                    f"Within {days} days: {due.title}",
                    due.what,
                    due.action,
                    due.link,
                    urgent=True,
                ),
                days,
            )
        )
    return out


def scan(root, config, today):
    """[(stem, text)] of the new records to write, none for a source filed already."""
    records = wt.read_records(root)
    parsed_records = [p for p in (wt.parse(t) for _, t in records) if p]
    states = {
        str(p[0]["source"]): p[0].get("state")
        for p in parsed_records
        if "source" in p[0]
    }
    taken = set(states)
    stems = {stem for stem, _ in records}
    owner = config.get("owner", "platform")
    made = []
    collected = collect(root, config, records, today)
    collected += reminders(collected, states, config, today)
    for due, lead in sorted(collected, key=lambda e: (e[0].day, e[0].source)):
        if due.day > today + timedelta(days=lead) or due.source in taken:
            continue
        taken.add(due.source)
        overdue = due.day < today
        kind = "problem-report" if overdue else "work-item"
        name = f"{today}-{wt.title_slug(due.title)}"
        suffix = 1
        while name in stems:
            suffix += 1
            name = f"{today}-{wt.title_slug(due.title)}-{suffix}"
        stems.add(name)
        description = f"{due.what} Source: `{due.link}`.\n\nWhat to do: {due.action}"
        made.append(
            (
                name,
                wt.record_text(
                    kind=kind,
                    owner=owner,
                    author=AUTHOR,
                    created=str(today),
                    title=due.title,
                    description=description
                    + f"\n\nAcceptance: the thing is dealt with before {due.day}, and"
                    " its source no longer names that date.",
                    due=str(due.day),
                    source=due.source,
                    priority="high" if overdue or due.urgent else "normal",
                    evidence=f"{due.what} The date has passed (today is {today}).",
                    reason="the date is written in a source that no change of the"
                    " repository is waiting on",
                    note=f"opened by due:scan from {due.source}",
                ),
            )
        )
    return made


def load_config(root, name):
    path = Path(root) / name
    return tomllib.loads(path.read_text()) if path.is_file() else {}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--config", default="due.toml")
    parser.add_argument("--today", default=None, help="yyyy-mm-dd, for a test")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)
    today = wt.day_of(args.today) if args.today else datetime.now(UTC).date()
    if today is None:
        parser.error("--today is not a date yyyy-mm-dd")
    root = Path(args.root).resolve()
    try:
        config = load_config(root, args.config)
    except tomllib.TOMLDecodeError as error:
        print(f"due:scan: {args.config}: {error}", file=sys.stderr)
        return 1
    faults = register_faults(root, config)
    if faults:
        for fault in faults:
            print(f"due:scan: {fault}", file=sys.stderr)
        return 1
    for stem, text in scan(root, config, today):
        if not args.dry_run:
            (root / "work" / f"{stem}.md").write_text(text)
        print(f"{'would create' if args.dry_run else 'created'} work/{stem}.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
