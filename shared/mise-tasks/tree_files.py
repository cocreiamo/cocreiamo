"""The files of a repository that its checks read: the ones git tracks and the
ones it does not ignore. Standard library only.

A generated or third-party tree that the repository ignores (a build output, a
cache, a dependency folder) is not the repository's own, so no check reads it.
The pointer `shared/` and the vendored `third_party/` are left out as well, and a
submodule is not entered: its files belong to another repository.
"""

import os
import subprocess
from pathlib import Path, PurePosixPath

NOT_OWN = ("shared", "third_party")


def repository_files(root):
    """Sorted relative paths (PurePosixPath) of the files of root that git tracks
    or does not ignore, without `shared/` and `third_party/` at any depth and
    without submodules. A tracked file that is deleted in the working tree is left
    out. Raises RuntimeError when root is not in a git repository."""
    root = Path(root)
    try:
        result = subprocess.run(
            [
                "git",
                "-C",
                str(root),
                "ls-files",
                "-z",
                "--cached",
                "--others",
                "--exclude-standard",
            ],
            check=True,
            capture_output=True,
            text=True,
        )
    except (OSError, subprocess.CalledProcessError) as error:
        detail = getattr(error, "stderr", "") or str(error)
        raise RuntimeError(
            f"{root}: git cannot list the files: {detail.strip()}"
        ) from error
    found = set()
    for name in result.stdout.split("\0"):
        path = PurePosixPath(name) if name else None
        if path is None or any(part in NOT_OWN for part in path.parts):
            continue
        # A submodule is listed as one entry that is a directory, not a file.
        if os.path.isfile(root / path):
            found.add(path)
    return sorted(found)
