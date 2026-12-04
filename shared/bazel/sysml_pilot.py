"""Running the SysML v2 Pilot Implementation: the library unpacked, its directories aliased, a process run."""

import re
import subprocess
import tarfile
import tempfile
from pathlib import Path

TIMEOUT_SECONDS = 300


def unpack_library(archive, into):
    """Unpack the pilot's library and return its directory.

    The exporter looks some library files up by URL-encoded path, and the directories of the
    library have spaces in their names (GAP-002): each such directory gets an alias with the
    encoded name.
    """
    with tarfile.open(archive) as tar:
        tar.extractall(into, filter="data")
    library = Path(into) / "sysml.library"
    for directory in list(library.rglob("*")):
        if directory.is_dir() and " " in directory.name:
            alias = directory.parent / directory.name.replace(" ", "%20")
            alias.symlink_to(directory.name)
    return library


def run(command, cwd=None, stdin=None):
    """Run the pilot; the output of both streams as text, and whether it finished in time and cleanly."""
    try:
        done = subprocess.run(
            command,
            cwd=cwd,
            input=stdin,
            capture_output=True,
            text=True,
            timeout=TIMEOUT_SECONDS,
            check=False,
        )
    except subprocess.TimeoutExpired as error:
        return (error.stdout or "") + (error.stderr or ""), False
    return done.stdout + done.stderr, done.returncode == 0


def quiet(output):
    """The pilot's output without the lines of its logger and its loading."""
    return "\n".join(
        line for line in output.splitlines() if not re.match(r"log4j|Reading ", line)
    )


def work_directory():
    return tempfile.TemporaryDirectory(prefix="sysml-")
