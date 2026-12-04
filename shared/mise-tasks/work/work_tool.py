"""Work records, the claim and the trailer of authorship (skills/working-modes/SKILL.md, memory/README.md).

  work_tool.py check [--root DIR]            the records of work/
  work_tool.py index [--root DIR]            write work/INDEX.md from the records (never committed: it is generated where it is read)
  work_tool.py index --check [--root DIR]    fail on a record that is not well formed and on a committed work/INDEX.md
  work_tool.py next [--root DIR] [--today D] the next occurrence of each closed record that has `every`
  work_tool.py claim RECORD --as WHO         create and push the branch work/<record stem>
  work_tool.py trailers [--base REF] [--strict]  the Authored-By or Assisted-By trailer of the commits of a pull request

Standard library only. The decisions are functions of the text they are given; git and the files
are touched only by the commands. Nothing here forces a push or deletes a branch.
"""

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import UTC, date, datetime, timedelta
from pathlib import Path

TYPES = (
    "work-item",
    "problem-report",
    "change-request",
    "decision-request",
    "incident",
    "discussion",
)
STATES = ("in-progress", "open", "future", "done", "dropped")
PRIORITIES = ("high", "normal", "low")
OUTCOMES = ("change", "record")
REQUIRED = ("type", "state", "owner", "author", "created")
OPTIONAL = (
    "assignee",
    "links",
    "touches",
    "priority",
    "outcome",
    "target",
    "satisfies",
    "satisfies-reason",
    "due",
    "every",
    "source",
    "scope",
    "integration",
)
EXPORTED = ("id", "title", "closed", "origin", "labels")
LISTS = ("links", "touches", "labels")

SLUG = r"[a-z0-9]+(-[a-z0-9]+)*"
STEM = re.compile(rf"^(\d{{4}}-\d{{2}}-\d{{2}})-{SLUG}$")
DATE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
WHO = rf"{SLUG} / [A-Za-z0-9._-]+ \([a-z0-9.-]+\)"
ASSISTED = rf"{SLUG} \([a-z0-9.-]+\)"
ASSIGNEE = re.compile(rf"^{WHO}$")
TRAILERS = (
    re.compile(rf"^Authored-By: {WHO}$"),
    re.compile(rf"^Assisted-By: {ASSISTED}$"),
)

BRANCH_PREFIX = "work/"
REMOTE = "origin"

# ---- Front matter -----------------------------------------------------------------


def scalar(value):
    value = value.strip()
    if value in ("null", "~"):
        return None
    if value.startswith("["):
        inner = value[1:-1].strip()
        items = re.findall(r'"(?:[^"\\]|\\.)*"|[^,\s][^,]*', inner)
        return [scalar(v) for v in items]
    if value.startswith('"'):
        return json.loads(value)
    return value


def parse(text):
    """(fields, body), or None when there is no front matter. A field is a scalar, a list
    (`[a, b]`, the same wrapped over lines by the formatter, or `key:` then `  - item`
    lines) or None; an empty `key:` is the empty string."""
    match = re.match(r"---\n(.*?)\n---\n(.*)", text, re.DOTALL)
    if not match:
        return None
    fields, key, wrapped = {}, None, None
    for line in match[1].splitlines():
        if wrapped is not None:
            wrapped.append(line.strip())
            if line.strip().endswith("]"):
                fields[key] = scalar(" ".join(wrapped))
                wrapped = None
        elif key is not None and fields[key] == "" and line.strip() == "[":
            wrapped = ["["]
        elif line.startswith("  - ") and key is not None:
            if not isinstance(fields[key], list):
                fields[key] = []
            fields[key].append(scalar(line[4:]))
        elif ":" in line and not line.startswith(" "):
            key, _, value = line.partition(":")
            fields[key] = scalar(value) if value.strip() else ""
    return fields, match[2]


# ---- Dates and recurrence ------------------------------------------------------------

ISO_EVERY = re.compile(r"^P(?:(\d+)Y)?(?:(\d+)M)?(?:(\d+)W)?(?:(\d+)D)?$")
SIMPLE_EVERY = re.compile(r"^(\d+) ?(day|week|month|year)s?$")


def parse_every(text):
    """(months, days) of a recurrence, an ISO 8601 duration of years, months, weeks and days
    (`P3M`, `P1Y`, `P2W`) or a simple form (`3 months`, `1 year`, `10 days`); None when it
    is neither or lasts no time."""
    text = str(text).strip()
    found = ISO_EVERY.match(text)
    if found and text != "P" and "T" not in text:
        years, months, weeks, days = (int(g or 0) for g in found.groups())
        result = (12 * years + months, 7 * weeks + days)
    elif found := SIMPLE_EVERY.match(text):
        count, unit = int(found[1]), found[2]
        result = {
            "day": (0, count),
            "week": (0, 7 * count),
            "month": (count, 0),
            "year": (12 * count, 0),
        }[unit]
    else:
        return None
    return result if result != (0, 0) else None


def add_every(day, every):
    """The date `every` after `day`; a month shorter than the day takes its last day."""
    months, days = parse_every(every)
    total = day.year * 12 + day.month - 1 + months
    year, month = divmod(total, 12)
    month += 1
    last = (date(year + (month == 12), month % 12 + 1, 1) - timedelta(days=1)).day
    return date(year, month, min(day.day, last)) + timedelta(days=days)


def day_of(value):
    """The date of `yyyy-mm-dd`, or None."""
    if not isinstance(value, str) or not DATE.match(value):
        return None
    try:
        return date.fromisoformat(value)
    except ValueError:
        return None


def title_slug(title, limit=60):
    """A lower-case slug of a title, cut at a word boundary."""
    slug = re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")
    if len(slug) > limit:
        slug = slug[:limit].rsplit("-", 1)[0]
    return slug or "item"


def record_text(
    *,
    kind,
    owner,
    author,
    created,
    title,
    description,
    due=None,
    every=None,
    source=None,
    priority="normal",
    evidence=None,
    reason,
    note,
):
    """The text of a new open record, with the sections `record_faults` requires."""
    head = [
        "---",
        f"type: {kind}",
        "state: open",
        f"owner: {owner}",
        f"author: {author}",
        f'created: "{created}"',
        f"priority: {priority}",
        "satisfies: none",
        f"satisfies-reason: {json.dumps(reason)}",
    ]
    for key, value in (("due", due), ("every", every), ("source", source)):
        if value:
            head.append(f"{key}: {json.dumps(str(value))}")
    head += ["links: []", "touches: []", "---", "", f"# {title}", ""]
    body = ["## Description", "", description.strip(), ""]
    if kind == "problem-report":
        body += ["## Evidence", "", (evidence or "No evidence recorded.").strip(), ""]
    body += ["## Log", "", f"- {created}T00:00Z {note}"]
    return "\n".join(head + body) + "\n"


def section(body, name):
    """The text of the section `## name` of a record body, or an empty string."""
    found = re.search(rf"(?ms)^## {re.escape(name)}\n\n(.*?)(?=^## |\Z)", body)
    return found[1].strip() if found else ""


# ---- The records ------------------------------------------------------------------


def record_faults(stem, text):
    """The faults of one work record whose file is `<stem>.md`."""
    named = STEM.match(stem)
    if not named:
        return [f"{stem}.md: the name is not <yyyy-mm-dd>-<slug> in lower case"]
    parsed = parse(text)
    if parsed is None:
        return [f"{stem}.md: no front matter"]
    fields, body = parsed
    faults = [f"{stem}.md: missing {key}" for key in REQUIRED if not fields.get(key)]
    known = REQUIRED + OPTIONAL + EXPORTED
    faults += [f"{stem}.md: unknown field {k}" for k in fields if k not in known]
    if fields.get("type") and fields["type"] not in TYPES:
        faults.append(f"{stem}.md: type {fields['type']!r} is not one of {TYPES}")
    if fields.get("state") and fields["state"] not in STATES:
        faults.append(f"{stem}.md: state {fields['state']!r} is not one of {STATES}")
    created = fields.get("created")
    if created and (not DATE.match(str(created)) or created != named[1]):
        faults.append(f"{stem}.md: created {created!r} is not the date of the name")
    priority = fields.get("priority")
    if priority and priority not in PRIORITIES:
        faults.append(f"{stem}.md: priority {priority!r} is not one of {PRIORITIES}")
    outcome = fields.get("outcome")
    if outcome and outcome not in OUTCOMES:
        faults.append(f"{stem}.md: outcome {outcome!r} is not one of {OUTCOMES}")
    for key in LISTS:
        value = fields.get(key, [])
        if not isinstance(value, list) or not all(isinstance(v, str) for v in value):
            faults.append(f"{stem}.md: {key} is not a list of strings")
    if fields.get("due") and day_of(str(fields["due"])) is None:
        faults.append(f"{stem}.md: due {fields['due']!r} is not a date yyyy-mm-dd")
    if fields.get("every"):
        if parse_every(fields["every"]) is None:
            faults.append(
                f"{stem}.md: every {fields['every']!r} is not an ISO 8601 duration"
                " (P3M) or a form like `3 months`"
            )
        if not fields.get("due"):
            faults.append(f"{stem}.md: every needs a due date to count from")
    if "source" in fields and not str(fields["source"]).strip():
        faults.append(f"{stem}.md: source is empty")
    assignee = fields.get("assignee") or ""
    state = fields.get("state")
    if state == "in-progress" and not ASSIGNEE.match(str(assignee)):
        faults.append(
            f"{stem}.md: in progress needs an assignee as <agent> / <instance> (<model>)"
        )
    if state in ("open", "future") and assignee:
        faults.append(f"{stem}.md: a record that is {state} has no assignee")
    if "integration" in fields:
        if fields.get("type") != "problem-report":
            faults.append(f"{stem}.md: integration belongs to a problem report")
        if not re.match(rf"^{SLUG}/{SLUG}$", str(fields["integration"])):
            faults.append(
                f"{stem}.md: integration {fields['integration']!r} is not"
                " <folder>/<interface>"
            )
        if not section(body, "Interface"):
            faults.append(
                f"{stem}.md: integration needs a non-empty section ## Interface"
            )
    if "origin" not in fields:
        headings = [line for line in body.splitlines() if line.startswith("## ")]
        needed = ["## Description"]
        if fields.get("type") == "problem-report":
            needed.append("## Evidence")
        faults += [
            f"{stem}.md: missing section {h}"
            for h in needed + ["## Log"]
            if h not in headings
        ]
        if "## Log" in headings and headings[-1] != "## Log":
            faults.append(f"{stem}.md: the Log is the last section")
    return faults


def read_records(root):
    """[(stem, text)] of the records of work/ (not README.md, not INDEX.md)."""
    directory = Path(root) / "work"
    return [
        (path.stem, path.read_text())
        for path in sorted(directory.glob("*.md"))
        if path.stem not in ("README", "INDEX")
    ]


def records_faults(records):
    faults = []
    for stem, text in records:
        faults += record_faults(stem, text)
    return faults


# ---- The index --------------------------------------------------------------------

STATE_TITLES = {
    "in-progress": "In progress",
    "open": "Open",
    "future": "Future",
    "done": "Done",
    "dropped": "Dropped",
}
INDEX_MARKER = "<!-- Generated by mise run work:index; never edit by hand. -->"


def title_of(stem, fields, body):
    if fields.get("title"):
        return fields["title"]
    heading = next((ln[2:] for ln in body.splitlines() if ln.startswith("# ")), None)
    return heading or stem


def escaped(title):
    return re.sub(r"([\\`*_\[\]<>])", r"\\\1", title)


def index_text(records):
    """The text of work/INDEX.md: records grouped by state, then by type, the higher
    priority first, then by name."""
    entries = []
    for stem, text in records:
        parsed = parse(text)
        if parsed is None:
            continue
        fields, body = parsed
        entries.append((stem, fields, title_of(stem, fields, body)))
    lines = [INDEX_MARKER, "", "# Work index", ""]
    for state in STATES:
        in_state = [e for e in entries if e[1].get("state") == state]
        if not in_state:
            continue
        lines += [f"## {STATE_TITLES[state]}", ""]
        for kind in TYPES:
            of_kind = [e for e in in_state if e[1].get("type") == kind]
            if not of_kind:
                continue
            lines += [f"### {kind.replace('-', ' ').capitalize()}", ""]
            rank = {p: i for i, p in enumerate(PRIORITIES)}
            for stem, fields, title in sorted(
                of_kind, key=lambda e: (rank.get(e[1].get("priority"), 1), e[0])
            ):
                detail = [f"owner {fields.get('owner')}"]
                if fields.get("priority"):
                    detail.append(f"priority {fields['priority']}")
                if fields.get("assignee"):
                    detail.append(f"assignee {fields['assignee']}")
                lines.append(f"- [{escaped(title)}]({stem}.md): {', '.join(detail)}")
            lines.append("")
    return "\n".join(lines).rstrip("\n") + "\n"


def index_faults(records, tracked):
    """What stops the index from being generated: a record that is not well formed, and an
    index that is committed, because two changes that edit one generated file conflict."""
    faults = records_faults(records)
    if tracked:
        faults.append(
            "work/INDEX.md is committed: it is generated by mise run work:index and never committed"
        )
    return faults


# ---- Git ---------------------------------------------------------------------------


def git(root, *args, check=True):
    return subprocess.run(
        ["git", "-C", str(root), *args], check=check, capture_output=True, text=True
    )


def stem_of(record):
    name = Path(record).name
    return name.removesuffix(".md")


def push_command(branch):
    """The one push of a claim: a new branch, never forced. A branch that exists is a
    rejection by the remote only if the claim commit is not its descendant, so the claim
    is a commit of its own (claimed_text) that no other claim can share."""
    return ["push", "--set-upstream", REMOTE, f"HEAD:refs/heads/{branch}"]


def claimed_text(text, assignee, now):
    """The record as claimed: in progress, assigned, with the claim at the end of the Log."""
    out = re.sub(
        r"^state: .*$", "state: in-progress", text, count=1, flags=re.MULTILINE
    )
    if re.search(r"^assignee:.*$", out, flags=re.MULTILINE):
        out = re.sub(
            r"^assignee:.*$", f"assignee: {assignee}", out, count=1, flags=re.MULTILINE
        )
    else:
        out = re.sub(
            r"^(owner: .*)$",
            rf"\1\nassignee: {assignee}",
            out,
            count=1,
            flags=re.MULTILINE,
        )
    return out.rstrip("\n") + f"\n- {now:%Y-%m-%dT%H:%MZ} claimed by {assignee}\n"


def claim(root, record, assignee, now, worktree=None):
    """Create and push work/<stem>. Returns (exit status, message)."""
    stem = stem_of(record)
    branch = BRANCH_PREFIX + stem
    if not ASSIGNEE.match(assignee):
        return 2, f"--as {assignee!r} is not <agent> / <instance> (<model>)"
    fetched = git(root, "fetch", REMOTE, "main", check=False)
    if fetched.returncode:
        return 1, f"cannot read the remote: {fetched.stderr.strip()}"
    if (
        git(
            root, "ls-remote", "--exit-code", "--heads", REMOTE, branch, check=False
        ).returncode
        == 0
    ):
        return 1, f"{branch} exists on the remote: the record is taken, pick the next"
    shown = git(root, "show", f"{REMOTE}/main:work/{stem}.md", check=False)
    if shown.returncode:
        return 1, f"work/{stem}.md is not on {REMOTE}/main"
    faults = record_faults(stem, shown.stdout)
    state = (parse(shown.stdout) or ({},))[0].get("state")
    if faults or state != "open":
        return 1, "; ".join(
            faults
        ) or f"the record is {state}, only an open one is claimed"
    path = Path(worktree) if worktree else Path(root) / ".cache" / "worktrees" / stem
    made = git(
        root, "worktree", "add", "-b", branch, str(path), f"{REMOTE}/main", check=False
    )
    if made.returncode:
        return 1, f"cannot create the worktree: {made.stderr.strip()}"
    target = path / "work" / f"{stem}.md"
    target.write_text(claimed_text(shown.stdout, assignee, now))
    git(path, "add", f"work/{stem}.md")
    git(
        path,
        "commit",
        "-m",
        "chore(work): claim a record",
        "-m",
        f"Authored-By: {assignee}",
    )
    pushed = git(path, *push_command(branch), check=False)
    if pushed.returncode:
        git(root, "worktree", "remove", "--force", str(path), check=False)
        git(root, "branch", "-D", branch, check=False)
        return (
            1,
            f"{branch} was rejected: the record is taken, pick the next ({pushed.stderr.strip()})",
        )
    return 0, f"claimed: {branch}, worktree {path}"


# ---- The trailer of authorship ----------------------------------------------------------


def trailer_faults(message):
    """The faults of the authorship trailer of one commit message: exactly one of
    `Authored-By: <agent> / <run> (<model>)` (an agent acting alone) and
    `Assisted-By: <agent> (<model>)` (a developer's copilot)."""
    lines = [
        ln
        for ln in message.splitlines()
        if ln.startswith(("Authored-By:", "Assisted-By:"))
    ]
    if not lines:
        return ["no Authored-By or Assisted-By trailer"]
    if len(lines) > 1:
        return ["more than one Authored-By or Assisted-By trailer"]
    if not any(form.match(lines[0]) for form in TRAILERS):
        wanted = (
            "Authored-By: <agent> / <run> (<model>) or Assisted-By: <agent> (<model>)"
        )
        return [f"{lines[0]!r} is not {wanted}"]
    return []


def commit_messages(root, base):
    listed = git(
        root, "log", "--no-merges", "--format=%h%x1f%B%x1e", f"{base}..HEAD"
    ).stdout
    return [e.strip("\n").split("\x1f", 1) for e in listed.split("\x1e") if e.strip()]


# ---- Commands -------------------------------------------------------------------------


def run_check(root):
    faults = records_faults(read_records(root))
    return faults


# ---- Recurrence ---------------------------------------------------------------------

NEXT_AUTHOR = "platform / work-next (script)"


def next_records(records, today):
    """[(stem, text)] of the occurrences to create: for each done record with `every` and
    `due`, one new open record due `every` after the closed one, unless a record whose
    source is `next:<stem>` exists already. The date counts from the due date, never from
    the day of closing, so a late close does not move the series. A record that is dropped
    ends its recurrence."""
    parsed = {stem: parse(text) for stem, text in records}
    taken = {
        str(p[0].get("source")) for p in parsed.values() if p and p[0].get("source")
    }
    taken_stems = set(parsed)
    made = []
    for stem, found in sorted(parsed.items()):
        if not found:
            continue
        fields, body = found
        if fields.get("state") != "done" or not fields.get("every"):
            continue
        due = day_of(str(fields.get("due")))
        if due is None or parse_every(fields["every"]) is None:
            continue
        source = f"next:{stem}"
        if source in taken:
            continue
        title = title_of(stem, fields, body)
        name = f"{today}-{title_slug(title)}"
        suffix = 1
        while name in taken_stems:
            suffix += 1
            name = f"{today}-{title_slug(title)}-{suffix}"
        taken_stems.add(name)
        taken.add(source)
        made.append(
            (
                name,
                record_text(
                    kind=fields.get("type")
                    if fields.get("type") in ("work-item", "problem-report")
                    else "work-item",
                    owner=fields.get("owner"),
                    author=NEXT_AUTHOR,
                    created=str(today),
                    title=title,
                    description=section(body, "Description")
                    or f"The next occurrence of {stem}.",
                    due=add_every(due, fields["every"]).isoformat(),
                    every=fields["every"],
                    source=source,
                    priority=fields.get("priority") or "normal",
                    evidence="The previous occurrence was closed; see its record.",
                    reason="a recurring record repeats the work of the one it follows",
                    note=f"opened by work:next after {stem} was closed",
                ),
            )
        )
    return made


def run_next(root, today):
    made = next_records(read_records(root), today)
    for stem, text in made:
        (Path(root) / "work" / f"{stem}.md").write_text(text)
        print(f"created work/{stem}.md")
    return []


def index_is_tracked(root):
    found = git(root, "ls-files", "--error-unmatch", "work/INDEX.md", check=False)
    return found.returncode == 0


def run_index(root, check):
    records = read_records(root)
    if check:
        return index_faults(records, index_is_tracked(root))
    (Path(root) / "work" / "INDEX.md").write_text(index_text(records))
    return []


def report(faults):
    for fault in faults:
        print(fault, file=sys.stderr)
    return 1 if faults else 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    for name in ("check", "index", "trailers", "claim", "next"):
        p = sub.add_parser(name)
        p.add_argument("--root", default=os.getcwd())
        if name == "next":
            p.add_argument("--today", default=None, help="yyyy-mm-dd, for a test")
        if name == "index":
            p.add_argument("--check", action="store_true")
        if name == "trailers":
            p.add_argument("--base", default=f"{REMOTE}/main")
            p.add_argument("--strict", action="store_true")
        if name == "claim":
            p.add_argument("record")
            p.add_argument(
                "--as", dest="who", default=os.environ.get("WORK_ASSIGNEE", "")
            )
            p.add_argument("--worktree")
    args = parser.parse_args(argv)
    if args.command == "check":
        return report(run_check(args.root))
    if args.command == "next":
        today = day_of(args.today) if args.today else datetime.now(UTC).date()
        if today is None:
            parser.error("--today is not a date yyyy-mm-dd")
        return report(run_next(args.root, today))
    if args.command == "index":
        return report(run_index(args.root, args.check))
    if args.command == "claim":
        status, message = claim(
            args.root, args.record, args.who, datetime.now(UTC), args.worktree
        )
        print(message, file=sys.stderr if status else sys.stdout)
        return status
    faults = []
    for commit, message in commit_messages(args.root, args.base):
        faults += [f"{commit}: {f}" for f in trailer_faults(message)]
    if not args.strict:
        for fault in faults:
            print(f"warning: {fault}", file=sys.stderr)
        return 0
    return report(faults)


if __name__ == "__main__":
    shutil.which("git") or sys.exit("git is required")
    sys.exit(main())
