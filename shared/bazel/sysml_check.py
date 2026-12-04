"""The test of a model: the pilot's interactive shell reads the files and no line may say ERROR: or WARNING:.

GAP-001: the pilot has no command line. Its interactive shell reads a model on standard input
and always exits 0, so the check is on what it prints. Each file is a cell of its own, numbered
from 1 in the order given, so a file may use what an earlier file declares and not what a later
one does.
"""

import argparse
import re
import sys
from pathlib import Path

import sysml_pilot


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--shell", required=True)
    parser.add_argument("--library", required=True)
    parser.add_argument("files", nargs="+")
    args = parser.parse_args()

    cells = "".join(f"%\n{Path(file).read_text()}\n%\n" for file in args.files)
    with sysml_pilot.work_directory() as work:
        library = sysml_pilot.unpack_library(args.library, work)
        output, finished = sysml_pilot.run(
            [args.shell, str(library)], stdin=cells + "%exit\n"
        )
    shown = sysml_pilot.quiet(output)
    print(shown)
    if not finished:
        print(
            "model_check: the pilot implementation failed or timed out", file=sys.stderr
        )
        return 1
    if re.search(r"(ERROR|WARNING):", shown):
        for number, file in enumerate(args.files, 1):
            if re.search(rf"(ERROR|WARNING):.*\({number}\.sysml ", shown):
                print(f"model_check: {number}.sysml is {file}", file=sys.stderr)
        print("model_check: the model has errors or warnings", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
