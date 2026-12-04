"""Which folders of the monorepo a change touches, for the `changes` job of ci.yml.

A folder is touched when a changed path lies under it. A change to `shared/`, to the root
configuration or to the workflows that run the checks touches every folder. A change that
cannot be diffed (no base) touches everything. The output is one `name=true|false` line per
folder, in the format of `$GITHUB_OUTPUT`; a slash in a folder name becomes a hyphen. The
`root` entry stands for the checks that span folders; it is true for every change.

Usage: changed_folders.py [--base SHA --head SHA] [--paths-from-stdin]
"""

import argparse
import json
import subprocess
import sys

FOLDERS = (
    "anima",
    "architecture",
    "infrastructure",
    "shared",
    "services/build-cache",
    "services/sites",
    "services/status",
    "releases",
    "www",
)
# What touches every folder: the tools, the shared checks and the workflows that run them.
EVERYWHERE_PREFIXES = (
    "shared/",
    ".github/workflows/ci.yml",
    ".github/workflows/check.yml",
)
EVERYWHERE_NAMES = ("mise.toml", "mise.lock", "lefthook.yml", "CODEOWNERS")
# The site workflow is shared by the two sites.
SITE_PATHS = (".github/workflows/site.yml", ".github/workflows/deploy-sites.yml")
SITE_FOLDERS = ("services/sites", "www")


def output_name(folder):
    return folder.replace("/", "-")


def touched(paths, everything=False):
    """{folder: bool} for every folder and `root`, from the changed paths."""
    paths = list(paths)
    wide = everything or any(
        p.startswith(EVERYWHERE_PREFIXES) or p in EVERYWHERE_NAMES for p in paths
    )
    result = {"root": True}
    for folder in FOLDERS:
        result[folder] = (
            wide
            or any(p.startswith(folder + "/") for p in paths)
            or (folder in SITE_FOLDERS and any(p in SITE_PATHS for p in paths))
        )
    return result


def changed_paths(base, head):
    """The changed paths, or None when there is nothing to diff against."""
    if not base or set(base) == {"0"}:
        return None
    done = subprocess.run(
        ["git", "diff", "--name-only", base, head],
        capture_output=True,
        text=True,
        check=False,
    )
    return None if done.returncode else done.stdout.splitlines()


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--base", default="")
    parser.add_argument("--head", default="HEAD")
    parser.add_argument("--paths-from-stdin", action="store_true")
    parser.add_argument(
        "--components",
        action="store_true",
        help="print one line components=<JSON list of the touched folders>",
    )
    args = parser.parse_args(argv)
    if args.paths_from_stdin:
        paths = sys.stdin.read().splitlines()
    else:
        paths = changed_paths(args.base, args.head)
    result = touched(paths or [], everything=paths is None)
    if args.components:
        print("components=" + json.dumps([f for f in FOLDERS if result.get(f)]))
        return 0
    for name, value in result.items():
        print(f"{output_name(name)}={'true' if value else 'false'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
