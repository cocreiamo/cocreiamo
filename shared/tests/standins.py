"""Stand-ins for the tools a script calls: they sit first on the path and record every
call, so a test of a refusal shows "the command went on" and nothing real ever runs
(skills/writing-fitness-functions/SKILL.md, rule 16).
"""

import os
import stat
import subprocess
from pathlib import Path

RECORD = 'printf \'%s\\n\' "$*" >> "$FAKE_DIR/$(basename "$0").calls"\n'


class StandIns:
    """A directory of fake commands. `add(name, body)` writes a shell script that records its
    arguments to `<name>.calls` and then runs `body`."""

    def __init__(self, directory):
        self.dir = Path(directory)
        self.bin = self.dir / "bin"
        self.bin.mkdir(parents=True, exist_ok=True)
        self.env = {
            **{k: v for k, v in os.environ.items() if k not in ("BASH_ENV", "ENV")},
            "FAKE_DIR": str(self.dir),
            "PATH": f"{self.bin}:{os.environ['PATH']}",
        }

    def add(self, name, body=""):
        path = self.bin / name
        path.write_text(f"#!/bin/bash\n{RECORD}{body}\n")
        path.chmod(path.stat().st_mode | stat.S_IXUSR)
        return path

    def calls(self, name):
        path = self.dir / f"{name}.calls"
        return path.read_text().splitlines() if path.exists() else []

    def file(self, name, text=""):
        (self.dir / name).write_text(text)

    def run(self, command, *, input=None, cwd=None, **env):
        return subprocess.run(
            [str(c) for c in command],
            input=input,
            capture_output=True,
            text=True,
            check=False,
            cwd=cwd,
            env={**self.env, **env},
        )
