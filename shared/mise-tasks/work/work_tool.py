"""Work records, the claim and the trailer of authorship (skills/working-modes/SKILL.md, memory/README.md).

  work_tool.py check [--root DIR]            the records of work/
  work_tool.py index [--root DIR]            write work/INDEX.md from the records
  work_tool.py index --check [--root DIR]    fail when work/INDEX.md differs from what index writes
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
from datetime import UTC, datetime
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
    assignee = fields.get("assignee") or ""
    state = fields.get("state")
    if state == "in-progress" and not ASSIGNEE.match(str(assignee)):
        faults.append(
            f"{stem}.md: in progress needs an assignee as <agent> / <instance> (<model>)"
        )
    if state in ("open", "future") and assignee:
        faults.append(f"{stem}.md: a record that is {state} has no assignee")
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


def index_faults(committed, expected):
    if committed is None:
        return ["work/INDEX.md is missing: run mise run work:index"]
    if committed != expected:
        return ["work/INDEX.md differs from the records: run mise run work:index"]
    return []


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


def run_index(root, check):
    path = Path(root) / "work" / "INDEX.md"
    expected = index_text(read_records(root))
    if check:
        return index_faults(path.read_text() if path.exists() else None, expected)
    path.write_text(expected)
    return []


def report(faults):
    for fault in faults:
        print(fault, file=sys.stderr)
    return 1 if faults else 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    for name in ("check", "index", "trailers", "claim"):
        p = sub.add_parser(name)
        p.add_argument("--root", default=os.getcwd())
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
