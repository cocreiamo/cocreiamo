"""The register of flaky tests (skills/triaging-a-failed-run/SKILL.md, rule 7).

  flaky_check.py [--root DIR] [--register FILE] [--today YYYY-MM-DD]

The register is a TOML file of the repository (default `tests/flaky.toml`), a list of
`[[flaky]]` tables with five fields, all required:

  test        the name of the test, as its runner reports it
  evidence    what was seen: the runs, the counts, the dates (never a secret)
  work-item   the stem of a record of work/ that owns the cause, open or in progress
  registered  the day the entry was written
  expires     the last day the entry holds, at most MAX_DAYS after `registered`

A missing file is an empty register. An entry fails the check when a field is missing, a
date is not a date, the entry is expired (today is after `expires`), it was registered
in the future, it lives longer than MAX_DAYS, its work item does not exist or is closed,
or the test is listed twice. Standard library only; each decision is a function of its
inputs, and the clock is a parameter.
"""

import argparse
import os
import re
import sys
import tomllib
from datetime import date, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "work")]

import work_tool

FIELDS = ("test", "evidence", "work-item", "registered", "expires")
MAX_DAYS = 30
OPEN_STATES = ("open", "in-progress")
DAY = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def day_of(value):
    """The date of `yyyy-mm-dd`, or None."""
    if not isinstance(value, str) or not DAY.match(value):
        return None
    try:
        return date.fromisoformat(value)
    except ValueError:
        return None


def entry_faults(entry, today, states):
    """The faults of one entry; `states` is {work item stem: state}, or None when the
    repository keeps no work/ to look in."""
    name = entry.get("test") or "an entry with no test"
    faults = [
        f"{name}: no {field}"
        for field in FIELDS
        if not isinstance(entry.get(field), str) or not entry[field].strip()
    ]
    faults += [
        f"{name}: field {field} is not one of {FIELDS}"
        for field in sorted(set(entry) - set(FIELDS))
    ]
    registered, expires = day_of(entry.get("registered")), day_of(entry.get("expires"))
    for field, value in (("registered", registered), ("expires", expires)):
        if entry.get(field) and value is None:
            faults.append(f"{name}: {field} {entry[field]!r} is not a date yyyy-mm-dd")
    if registered and registered > today:
        faults.append(f"{name}: registered on {registered}, which is in the future")
    if expires and expires < today:
        faults.append(
            f"{name}: expired on {expires}; fix the cause and remove the entry, or"
            " write a new one with fresh evidence"
        )
    if registered and expires:
        if expires < registered:
            faults.append(f"{name}: expires before it was registered")
        elif expires > registered + timedelta(days=MAX_DAYS):
            faults.append(
                f"{name}: expires more than {MAX_DAYS} days after it was registered"
            )
    item = entry.get("work-item")
    if item and states is not None:
        if item not in states:
            faults.append(f"{name}: work item {item} is not a record of work/")
        elif states[item] not in OPEN_STATES:
            faults.append(
                f"{name}: work item {item} is {states[item]}; the cause is not owned"
            )
    return faults


def register_faults(entries, today, states):
    """The faults of the register: each entry's, and a test listed twice."""
    faults = []
    seen = set()
    for entry in entries:
        faults += entry_faults(entry, today, states)
        test = entry.get("test")
        if test in seen:
            faults.append(f"{test}: listed twice")
        seen.add(test)
    return faults


def work_states(root):
    """{stem: state} of the records of work/, or None when the repository has no work/."""
    if not (Path(root) / "work").is_dir():
        return None
    states = {}
    for stem, text in work_tool.read_records(root):
        parsed = work_tool.parse(text)
        states[stem] = parsed[0].get("state") if parsed else None
    return states


def run(root, register, today):
    path = root / register
    if not path.is_file():
        return 0
    try:
        entries = tomllib.loads(path.read_text()).get("flaky", [])
    except tomllib.TOMLDecodeError as error:
        print(f"flaky:check: {register}: {error}", file=sys.stderr)
        return 1
    faults = register_faults(entries, today, work_states(root))
    for line in faults:
        print(f"flaky:check: {line}", file=sys.stderr)
    return 1 if faults else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--register", default="tests/flaky.toml")
    parser.add_argument(
        "--today", default=None, help="yyyy-mm-dd, for a test of the clock"
    )
    args = parser.parse_args()
    today = day_of(args.today) if args.today else date.today()
    if today is None:
        parser.error("--today is not a date yyyy-mm-dd")
    sys.exit(run(Path(args.root).resolve(), args.register, today))


if __name__ == "__main__":
    main()
