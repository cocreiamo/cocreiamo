#!/usr/bin/env python3
# MISE description="Print the test files of a folder that only its test task runs: those its BUILD.bazel lists as mise_only"
"""The files of `mise_only` in the pytest_suite of the BUILD.bazel of the working directory.

Every other test file of the folder is a Bazel target, run by `bazelisk test` and by the affected job
of ci.yml; the coverage test (`everyTestFileIsRunByATarget`) holds that each file is one or the other.
Fails when the folder declares no such list, so the test task never runs nothing by mistake.
"""

import re
import sys
from pathlib import Path


def mise_only_files(build_text, directory="tests"):
    block = re.search(r"mise_only\s*=\s*\{(.*?)\}", build_text, re.DOTALL)
    if not block:
        return None
    return [
        f"{directory}/{name}" for name in re.findall(r'"(test_\w+\.py)"\s*:', block[1])
    ]


def main():
    files = mise_only_files((Path.cwd() / "BUILD.bazel").read_text())
    if not files:
        print(
            "mise_only_files: BUILD.bazel lists no mise_only test file", file=sys.stderr
        )
        return 1
    print(" ".join(files))
    return 0


if __name__ == "__main__":
    sys.exit(main())
