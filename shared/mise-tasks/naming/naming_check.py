"""Check that every name of a repository belongs to a declared class and matches
the formula of its class (skills/naming/SKILL.md, naming.toml).

The organization's register is standards/naming.toml; a repository's own
naming.toml, at its root, adds classes of its own and may only add a legacy form to a
class of the organization. Standard library only.

Usage: naming_check.py [--root DIR] [--live] [--org NAME] [--report] [--list]
"""

import argparse
import os
import re
import subprocess
import sys
import tomllib
from pathlib import Path, PurePosixPath

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import tree_files

REQUIRED = (
    "check",
    "counter_example",
    "discover",
    "example",
    "grammar",
    "max_length",
    "owner",
    "pattern",
    "scope",
)
OPTIONAL = ("accepted_names", "legacy_end", "legacy_max", "legacy_pattern")
ACCEPTED = re.compile(r"^[A-Za-z0-9_.-]+: \S.*$")
SCOPES = ("organization", "repository")
CHECKS = ("static", "live")
ORGANIZATION_OWNERS = ("platform", "product")
CLASS_NAME = re.compile(r"^[a-z][a-z0-9]*(-[a-z0-9]+)*$")
END = re.compile(r"^(\d{4}-\d{2}-\d{2}|event: .+|until revoked)$")
LIVE_KINDS = (
    "gh:forks",
    "gh:org-secrets",
    "gh:org-variables",
    "gh:package-tags",
    "gh:pr-titles",
    "gh:repos",
    "git:branches",
    "git:subjects",
    "git:tags",
)
DECLARE = "declare its class in naming.toml or rename it"


class Unavailable(Exception):
    """A live source that cannot be read here (no network, no token, no scope)."""


# ---- The register ------------------------------------------------------------------


def read_register(path):
    """(classes, pending) of a register file."""
    data = tomllib.loads(Path(path).read_text())
    pending = data.pop("pending", [])
    return data, pending


def is_live(source):
    return source.startswith(("git:", "gh:"))


def sources(discover):
    return [discover] if isinstance(discover, str) else list(discover)


def legacy_field_faults(where, table):
    """The legacy fields of a table go together and say how many remain."""
    faults = []
    if "legacy_pattern" in table:
        try:
            re.compile(table["legacy_pattern"])
        except re.error as error:
            faults.append(f"{where}: legacy_pattern does not compile ({error})")
        if not table["legacy_pattern"].startswith("^") or not table[
            "legacy_pattern"
        ].endswith("$"):
            faults.append(f"{where}: legacy_pattern is not anchored with ^ and $")
    if "legacy_end" in table and not END.match(str(table["legacy_end"])):
        faults.append(f"{where}: legacy_end is not a date, an event or until revoked")
    for item in table.get("accepted_names", []):
        if not isinstance(item, str) or not ACCEPTED.match(item):
            faults.append(
                f"{where}: accepted name {item!r} is not 'NAME: its consumer'"
            )
    if "legacy_max" in table and (
        not isinstance(table["legacy_max"], int) or table["legacy_max"] < 0
    ):
        faults.append(f"{where}: legacy_max is not a count")
    return faults


def register_faults(classes, pending, scope, label="naming.toml", organization=()):
    """Faults of a register: sorted, every field, a pattern that matches its
    example and not its counter-example, a known discovery, a valid owner. In a
    repository's register, a table named like a class of the organization only
    carries legacy fields."""
    faults = []
    names = list(classes)
    if names != sorted(names):
        faults.append(f"{label}: the classes are not sorted by name")
    for name, table in classes.items():
        where = f"{label}: [{name}]"
        if not CLASS_NAME.match(name):
            faults.append(f"{where}: the class name is not kebab case")
        if not isinstance(table, dict):
            faults.append(f"{where}: not a table")
            continue
        if name in organization:
            extra = sorted(set(table) - set(OPTIONAL))
            faults += [
                f"{where}: redeclares {k} of a class of the organization" for k in extra
            ]
            faults += legacy_field_faults(where, table)
            continue
        missing = [k for k in REQUIRED if k not in table]
        faults += [f"{where}: missing {k}" for k in missing]
        unknown = sorted(set(table) - set(REQUIRED) - set(OPTIONAL))
        faults += [f"{where}: unknown field {k}" for k in unknown]
        if missing:
            continue
        faults += table_faults(where, table, scope)
    for entry in pending:
        for key in ("class", "owner", "reason"):
            if not entry.get(key):
                faults.append(f"{label}: [[pending]] without {key}")
        if entry.get("class") in classes:
            faults.append(f"{label}: {entry['class']} is pending and declared")
    return faults


def table_faults(where, table, scope):
    faults = []
    if table["scope"] != scope:
        faults.append(f"{where}: scope is {table['scope']!r}, not {scope!r}")
    owners = ORGANIZATION_OWNERS if scope == "organization" else None
    if not table["owner"] or (owners and table["owner"] not in owners):
        faults.append(f"{where}: owner {table['owner']!r} is not valid")
    if table["check"] not in CHECKS:
        faults.append(f"{where}: check {table['check']!r} is not in {CHECKS}")
    if not isinstance(table["max_length"], int) or table["max_length"] < 1:
        faults.append(f"{where}: max_length is not a positive integer")
        return faults
    for key in ("grammar", "example", "counter_example"):
        if not isinstance(table[key], str) or not table[key]:
            faults.append(f"{where}: {key} is empty")
            return faults
    patterns = {}
    for key in ("pattern", *[k for k in OPTIONAL if k == "legacy_pattern"]):
        if key not in table:
            continue
        try:
            patterns[key] = re.compile(table[key])
        except re.error as error:
            faults.append(f"{where}: {key} does not compile ({error})")
            return faults
        if not (table[key].startswith("^") and table[key].endswith("$")):
            faults.append(f"{where}: {key} is not anchored with ^ and $")
    faults += legacy_field_faults(where, table)
    legacy_keys = [k in table for k in ("legacy_pattern", "legacy_end", "legacy_max")]
    if any(legacy_keys) and not all(legacy_keys):  # in the register of the organization
        faults.append(f"{where}: legacy_pattern, legacy_end and legacy_max go together")
    for source in sources(table["discover"]):
        if not discovery_known(source):
            faults.append(f"{where}: unknown discovery {source!r}")
    live = [is_live(s) for s in sources(table["discover"])]
    if table["check"] == "live" and not all(live):
        faults.append(f"{where}: a live class discovers only from the platform")
    if table["check"] == "static" and all(live):
        faults.append(f"{where}: a static class has a source in the files")
    if "pattern" not in patterns:
        return faults
    if not patterns["pattern"].match(table["example"]):
        faults.append(f"{where}: the example does not match the pattern")
    if len(table["example"]) > table["max_length"]:
        faults.append(f"{where}: the example is over max_length")
    if patterns["pattern"].match(table["counter_example"]):
        faults.append(f"{where}: the counter-example matches the pattern")
    if "legacy_pattern" in patterns and patterns["legacy_pattern"].match(
        table["counter_example"]
    ):
        faults.append(f"{where}: the counter-example matches the legacy pattern")
    return faults


def discovery_known(source):
    if source.startswith("glob:"):
        return bool(source[5:].partition("#")[0]) and source.partition("#")[2] in (
            "",
            "task",
        )
    if source.startswith("grep:"):
        path, sep, regex = source[5:].partition("#")
        try:
            re.compile(regex)
        except re.error:
            return False
        return bool(path and sep and regex)
    return source in ("workflow:names", "workflow:jobs") or source in LIVE_KINDS


def merge_registers(organization, own):
    """The classes of the organization and of a repository together, and the
    faults of the merge: a repository declares its own classes and only adds a
    legacy form to a class of the organization."""
    merged = {k: dict(v) for k, v in organization.items()}
    faults = []
    for name, table in own.items():
        if name in organization:
            extra = sorted(set(table) - set(OPTIONAL))
            if extra:
                faults.append(
                    f"naming.toml: [{name}] redeclares a class of the organization"
                    f" ({', '.join(extra)}); only legacy_pattern and legacy_end may be added"
                )
            else:
                merged[name].update(table)
        else:
            merged[name] = dict(table)
    return dict(sorted(merged.items())), faults


# ---- Discovery -----------------------------------------------------------------------


def walk(root):
    """(relative path, is a directory) of everything under root that git tracks or
    does not ignore, without the pointer and vendored directories. A directory is
    listed when a file is under it."""
    files = tree_files.repository_files(root)
    directories = {parent for path in files for parent in path.parents}
    directories.discard(PurePosixPath("."))
    for directory in sorted(directories):
        yield directory, True
    for path in files:
        yield path, False


def task_name(path):
    """The command a file of mise-tasks/ is, or None for a helper (a file with
    an extension) and for the directory itself."""
    parts = list(path.parts[1:])
    if not parts or "." in parts[-1]:
        return None
    if parts[-1] == "_default":
        parts.pop()
    return ":".join(parts) or None


def discover_static(root, source, entries):
    """[(name, where)] of one source in the files of root."""
    kind, _, rest = source.partition(":")
    if kind == "glob":
        pattern, _, derive = rest.partition("#")
        directories = pattern.endswith("/")
        found = []
        for path, is_directory in entries:
            if is_directory != directories or not path.full_match(pattern.rstrip("/")):
                continue
            if derive == "task":
                name = task_name(path)
            else:
                name = path.name
            if name:
                found.append((name, str(path)))
        return found
    if kind == "grep":
        pattern, _, regex = rest.partition("#")
        compiled = re.compile(regex, re.MULTILINE)
        found = []
        for path, is_directory in entries:
            if is_directory or not path.full_match(pattern):
                continue
            file = root / path
            if file.stat().st_size > 2_000_000:
                continue
            try:
                text = file.read_text()
            except UnicodeDecodeError, OSError:
                continue
            for match in compiled.finditer(text):
                groups = [g for g in match.groups() if g is not None]
                found.append((" ".join(groups) if groups else match[0], str(path)))
        return found
    if source in ("workflow:names", "workflow:jobs"):
        return workflow_names(root, entries, source.endswith("jobs"))
    return []


def workflow_names(root, entries, jobs):
    found = []
    for path, is_directory in entries:
        if is_directory or not path.full_match(".github/workflows/*.y*ml"):
            continue
        text = (root / path).read_text()
        if not jobs:
            match = re.search(r"^name:\s*(.+?)\s*(?:#.*)?$", text, re.MULTILINE)
            if match:
                found.append((match[1].strip("'\""), str(path)))
            continue
        block = re.search(r"^jobs:\s*\n((?:(?:[ \t].*)?\n)*)", text, re.MULTILINE)
        if block:
            for match in re.finditer(
                r"^  ([A-Za-z0-9_-]+):\s*(?:#.*)?$", block[1], re.MULTILINE
            ):
                found.append((match[1], str(path)))
    return found


def run(command, root=None):
    try:
        result = subprocess.run(
            command, cwd=root, check=True, capture_output=True, text=True
        )
    except (OSError, subprocess.CalledProcessError) as error:
        detail = getattr(error, "stderr", "") or str(error)
        raise Unavailable(f"{' '.join(command[:3])}: {detail.strip()[:120]}") from error
    return [line for line in result.stdout.splitlines() if line]


def repository_slug(root):
    url = run(["git", "-C", str(root), "remote", "get-url", "origin"])[0]
    match = re.search(r"github\.com[:/]([^/]+/[^/]+?)(?:\.git)?$", url)
    if not match:
        raise Unavailable("the origin is not a GitHub repository")
    return match[1]


def discover_live(root, source, organization):
    """[(name, where)] of a source that only the platform or git history knows."""
    if source == "git:branches":
        refs = run(
            ["git", "-C", str(root), "for-each-ref", "--format=%(refname:short)"]
            + ["refs/remotes/origin"]
        )
        names = [r.removeprefix("origin/") for r in refs]
        names = [n for n in names if n not in ("origin", "HEAD")]
    elif source == "git:tags":
        names = run(
            ["git", "-C", str(root), "for-each-ref", "--format=%(refname:short)"]
            + ["refs/tags"]
        )
    elif source == "git:subjects":
        names = run(["git", "-C", str(root), "log", "--format=%s"])
    elif source == "gh:pr-titles":
        names = run(
            ["gh", "pr", "list", "-R", repository_slug(root), "--state", "all"]
            + ["--limit", "1000", "--json", "title", "-q", ".[].title"]
        )
    elif source in ("gh:repos", "gh:forks"):
        kind = "--source" if source == "gh:repos" else "--fork"
        names = run(
            ["gh", "repo", "list", organization, kind, "--limit", "300"]
            + [
                "--json",
                "name,isPrivate",
                "-q",
                ".[] | select(.isPrivate | not) | .name",
            ]
        )
    elif source in ("gh:org-secrets", "gh:org-variables"):
        key = source.split("-")[-1]
        names = run(
            ["gh", "api", f"orgs/{organization}/actions/{key}", "--paginate"]
            + ["-q", f".{key}[].name"]
        )
    elif source == "gh:package-tags":
        names = []
        packages = run(
            ["gh", "api", f"orgs/{organization}/packages?package_type=container"]
            + ["--paginate", "-q", ".[].name"]
        )
        for package in packages:
            escaped = package.replace("/", "%2F")
            names += run(
                [
                    "gh",
                    "api",
                    f"orgs/{organization}/packages/container/{escaped}/versions",
                ]
                + ["--paginate", "-q", ".[].metadata.container.tags[]"]
            )
    else:
        raise Unavailable(f"unknown source {source}")
    return [(n, source) for n in names]


def discover(root, classes, live=False, organization="cocreiamo"):
    """({class: [(name, where)]}, [notes]) for every class: the files, and the
    platform when live is set; a source that cannot be read is a note."""
    entries = list(walk(root))
    found, notes, cache = {}, [], {}
    for name, table in classes.items():
        found[name] = []
        for source in sources(table["discover"]):
            if source not in cache:
                try:
                    if is_live(source):
                        cache[source] = (
                            discover_live(root, source, organization) if live else None
                        )
                    else:
                        cache[source] = discover_static(root, source, entries)
                except Unavailable as error:
                    cache[source] = None
                    notes.append(f"not discoverable, unverified: {source}: {error}")
            found[name] += cache[source] or []
    return found, notes


# ---- The check -------------------------------------------------------------------------


def check_names(classes, found):
    """{class: {"members": n, "legacy": n}} and the faults. Classes that discover
    from the same sources share their members: a member must belong to one of them."""
    faults, counts, groups = [], {}, {}
    for name, table in classes.items():
        groups.setdefault(tuple(sources(table["discover"])), []).append(name)
        counts[name] = {"members": 0, "legacy": 0, "faults": 0}
    for group in groups.values():
        members = {}
        for name in group:
            for member, where in found.get(name, []):
                members.setdefault(member, where)
        for member, where in members.items():
            kind, owner = judge(classes, group, member)
            counts[owner]["members"] += 1
            if kind == "legacy":
                counts[owner]["legacy"] += 1
            elif kind != "ok":
                counts[owner]["faults"] += 1
                faults.append(f"{where}: {kind}")
    return counts, faults


def accepted(table, member):
    """Whether the register lists the name, with its consumer, as one that a
    tool fixes (`NAME: consumer`)."""
    return any(
        item.partition(":")[0] == member for item in table.get("accepted_names", [])
    )


def judge(classes, group, member):
    """(ok or legacy or the sentence that says what is wrong with the name, the
    class that holds it)."""
    legacy = None
    reasons = []
    for name in group:
        table = classes[name]
        long = len(member) > table["max_length"]
        if (re.match(table["pattern"], member) and not long) or accepted(table, member):
            return "ok", name
        if "legacy_pattern" in table and re.match(table["legacy_pattern"], member):
            legacy = legacy or name
        reasons.append((name, table, long))
    if legacy:
        return "legacy", legacy
    kind = _fault_sentence(reasons, member)
    return kind, group[0]


def _fault_sentence(reasons, member):
    group = reasons
    if len(group) == 1:
        name, table, long = reasons[0]
        why = (
            f"{len(member)} characters, over {table['max_length']}"
            if long
            else f"does not match {table['grammar']}"
        )
        return (
            f"{member!r} is a {name} but {why} (for example {table['example']!r});"
            f" {DECLARE}"
        )
    names = ", ".join(n for n, _, _ in reasons)
    return f"{member!r} belongs to no class of {names}; {DECLARE}"


def merged_legacy_faults(merged):
    """A class with a legacy form says its end and how many names remain."""
    return [
        f"naming.toml: [{name}] has a legacy_pattern without {key}"
        for name, table in merged.items()
        if "legacy_pattern" in table
        for key in ("legacy_end", "legacy_max")
        if key not in table
    ]


def ratchet_faults(merged, counts, live):
    """The legacy names of a class never exceed legacy_max, and where the files
    show every member the maximum is the count: it only goes down, and a repository
    states it in its own naming.toml."""
    faults = []
    for name, table in merged.items():
        if "legacy_max" not in table:
            continue
        found, limit = counts[name]["legacy"], table["legacy_max"]
        if found > limit:
            faults.append(
                f"naming.toml: [{name}] has {found} legacy names, over legacy_max {limit};"
                f" rename the new ones"
            )
        elif found < limit and (table["check"] == "static" or live):
            faults.append(
                f"naming.toml: [{name}] has {found} legacy names, under legacy_max {limit};"
                f" lower legacy_max to {found} (it only goes down)"
            )
    return faults


def empty_class_faults(classes, found, own, live):
    """A class of the repository with no member is not declared."""
    return [
        f"naming.toml: [{name}] has no member in this repository: it is not a class"
        f" until something is found; remove it or fix its discovery"
        for name in own
        if not found.get(name) and (live or classes[name]["check"] == "static")
    ]


def own_register(root, organization_path):
    path = Path(root) / "naming.toml"
    if path.exists() and path.resolve() != Path(organization_path).resolve():
        return read_register(path)
    return {}, []


def check_repository(root, organization_path, live=False, organization="cocreiamo"):
    """(faults, notes, counts, classes) of a repository."""
    root = Path(root)
    classes, pending = read_register(organization_path)
    faults = register_faults(
        classes, pending, "organization", "naming.toml (organization)"
    )
    own, own_pending = own_register(root, organization_path)
    faults += register_faults(
        own, own_pending, "repository", organization=tuple(classes)
    )
    merged, merge_faults = merge_registers(classes, own)
    faults += merge_faults
    faults += merged_legacy_faults(merged)
    if faults:
        return faults, [], {}, merged
    found, notes = discover(root, merged, live, organization)
    counts, name_faults = check_names(merged, found)
    faults += name_faults
    faults += ratchet_faults(merged, counts, live)
    faults += empty_class_faults(
        merged, found, [n for n in own if n not in classes], live
    )
    for entry in pending + own_pending:
        notes.append(f"pending: {entry['class']} ({entry['owner']}): {entry['reason']}")
    for name, table in merged.items():
        if counts[name]["legacy"]:
            notes.append(
                f"legacy: {counts[name]['legacy']} names of {name} in the form of"
                f" {table['legacy_end']}"
            )
        if table["check"] == "live" and not live:
            notes.append(f"not checked in the files: {name} (needs --live)")
    return faults, notes, counts, merged


def main(argv=None):
    here = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=os.environ.get("MISE_PROJECT_ROOT", "."))
    parser.add_argument(
        "--register", default=str(here.parent.parent / "standards" / "naming.toml")
    )
    parser.add_argument("--live", action="store_true")
    parser.add_argument("--org", default="cocreiamo")
    parser.add_argument("--report", action="store_true")
    args = parser.parse_args(argv)
    faults, notes, counts, classes = check_repository(
        args.root, args.register, args.live, args.org
    )
    for fault in faults:
        print(f"naming: {fault}")
    for note in notes:
        print(f"naming: note: {note}", file=sys.stderr)
    if args.report:
        print("class\towner\tmembers\tlegacy\tmismatches")
        for name, count in counts.items():
            print(
                f"{name}\t{classes[name]['owner']}\t{count['members']}"
                f"\t{count['legacy']}\t{count['faults']}"
            )
    if faults:
        print(f"naming: {len(faults)} faults", file=sys.stderr)
        return 1
    print(f"naming: ok, {len(classes)} classes", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
