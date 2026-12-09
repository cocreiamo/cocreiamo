"""Third-party snapshots are refreshed from upstream (requirements/third-party-snapshots-are-refreshed-from-upstream.sysml).

  third_party_refresh.py --check [--root DIR]
  third_party_refresh.py --fix [--root DIR]
  third_party_refresh.py [--root DIR] [--dry-run] NAME...

`--check` compares the forks named in `copy.bara.sky` (the `third_party(...)` lines) with the
`fork` and `fork_ref` of each `third_party/<name>/METADATA.toml`; a fork renamed in one and not
the other is a fault. Nothing else in the repository names a fork.

`--fix` writes the `fork` and `fork_ref` of each METADATA.toml from copy.bara.sky, so a rename of a
fork is made in copy.bara.sky and nowhere else.

With names, it runs the Copybara workflow `third-party-<name>` into a temporary folder, then
replaces `third_party/<name>/` with it (the METADATA.toml stays) and rewrites the commits, the
`ahead_by`/`behind_by` and the date of METADATA.toml. It changes files only; the pull request
that carries them is opened by the caller, one per fork.
"""

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import UTC, datetime
from pathlib import Path

CALL = re.compile(
    r'^third_party\("([^"]+)",\s*"([^"]+)",\s*"([^"]+)"\)\s*$', re.MULTILINE
)


def workflows(sky_text):
    """{name: (fork URL, ref)} of the third_party(...) lines of copy.bara.sky."""
    return {name: (fork, ref) for name, fork, ref in CALL.findall(sky_text)}


def field(text, key):
    found = re.search(rf'^{key} = "([^"]*)"', text, re.MULTILINE)
    return found.group(1) if found else None


def drift(root):
    """The faults between the workflows and the METADATA.toml files that exist."""
    sky = workflows((root / "copy.bara.sky").read_text())
    faults = []
    folders = root / "third_party"
    present = (
        {d.name for d in folders.iterdir() if d.is_dir()} if folders.is_dir() else None
    )
    for name, (fork, ref) in sky.items():
        meta = folders / name / "METADATA.toml"
        if not meta.is_file():
            if present is not None and name in present:
                faults.append(f"third_party/{name} has no METADATA.toml")
            continue
        text = meta.read_text()
        if field(text, "fork") != fork or field(text, "fork_ref") != ref:
            faults.append(
                f"copy.bara.sky names {fork} at {ref} for {name}, METADATA.toml says "
                f"{field(text, 'fork')} at {field(text, 'fork_ref')}"
            )
    if present is not None:
        faults += [
            f"third_party/{name} has no workflow in copy.bara.sky"
            for name in sorted(present - set(sky))
        ]
    return faults


def fix(root):
    """Write the fork and its ref of copy.bara.sky into each METADATA.toml; the names changed."""
    changed = []
    for name, (fork, ref) in workflows((root / "copy.bara.sky").read_text()).items():
        meta = root / "third_party" / name / "METADATA.toml"
        if not meta.is_file():
            continue
        before = meta.read_text()
        text = before
        for key, value in (("fork", fork), ("fork_ref", ref)):
            text = re.sub(
                rf'^({key} = )"[^"]*"',
                lambda m, v=value: f'{m.group(1)}"{v}"',
                text,
                count=1,
                flags=re.M,
            )
        if text != before:
            meta.write_text(text)
            changed.append(name)
    return changed


def rewrite_metadata(text, upstream_commit, fork_commit, ahead, behind, today):
    """METADATA.toml with the values of this refresh; every comment and other field stays."""
    for key, value in (
        ("upstream_commit", f'"{upstream_commit}"'),
        ("fork_commit", f'"{fork_commit}"'),
        ("ahead_by", str(ahead)),
        ("behind_by", str(behind)),
        ("imported", f'"{today}"'),
    ):
        text, count = re.subn(
            rf"^({key} = )[^#\n]*?(\s*(#.*)?)$",
            lambda m, v=value: m.group(1) + v + m.group(2),
            text,
            count=1,
            flags=re.MULTILINE,
        )
        if count != 1:
            raise ValueError(f"METADATA.toml has no field {key}")
    return text


def run(cmd, **kw):
    return subprocess.run(cmd, check=True, capture_output=True, text=True, **kw).stdout


def head(url, ref):
    out = run(["git", "ls-remote", url, ref, f"refs/heads/{ref}", f"refs/tags/{ref}"])
    return out.split()[0]


def compare(upstream, ref, fork_ref, fork):
    """(ahead, behind) of the fork over upstream, read from the platform."""
    up = "/".join(upstream.removeprefix("https://github.com/").split("/")[:2])
    owner = fork.removeprefix("https://github.com/").split("/")[0]
    out = run(
        [
            "gh",
            "api",
            f"repos/{up}/compare/{ref}...{owner}:{fork_ref}",
            "--jq",
            "[.ahead_by,.behind_by]",
        ]
    )
    ahead, behind = json.loads(out)
    return ahead, behind


def refresh(root, name, today):
    meta_path = root / "third_party" / name / "METADATA.toml"
    text = meta_path.read_text()
    fork, fork_ref = field(text, "fork"), field(text, "fork_ref")
    upstream, upstream_ref = field(text, "upstream"), field(text, "upstream_ref")
    with tempfile.TemporaryDirectory() as out:
        run(
            [
                "mise",
                "run",
                "//shared:third_party:copybara",
                f"third-party-{name}",
                "--folder-dir",
                out,
            ],
            cwd=root,
        )
        target = root / "third_party" / name
        for child in target.iterdir():
            if child.name == "METADATA.toml":
                continue
            shutil.rmtree(child) if child.is_dir() else child.unlink()
        for child in Path(out).iterdir():
            if child.name == "METADATA.toml":
                continue
            destination = target / child.name
            if child.is_dir():
                shutil.copytree(child, destination, symlinks=True)
            else:
                shutil.copy2(child, destination, follow_symlinks=False)
    ahead, behind = compare(upstream, upstream_ref, fork_ref, fork)
    meta_path.write_text(
        rewrite_metadata(
            text,
            head(upstream, upstream_ref),
            head(fork, fork_ref),
            ahead,
            behind,
            today,
        )
    )


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("names", nargs="*")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--fix", action="store_true")
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--today", default=datetime.now(UTC).date().isoformat())
    args = parser.parse_args(argv)
    root = Path(args.root).resolve()
    if args.fix:
        for name in fix(root):
            print(f"fixed third_party/{name}/METADATA.toml")
        return 0
    if args.check or not args.names:
        faults = drift(root)
        for fault in faults:
            print(f"third_party:update: {fault}", file=sys.stderr)
        return 1 if faults else 0
    sky = workflows((root / "copy.bara.sky").read_text())
    for name in args.names:
        if name not in sky:
            print(f"third_party:update: no workflow for {name}", file=sys.stderr)
            return 1
        refresh(root, name, args.today)
        print(f"refreshed third_party/{name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
