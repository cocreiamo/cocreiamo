"""The action that exports a model to JSON with the pilot's stand-alone exporter.

The exporter reads a directory, every .sysml file in it at any depth, as one model; packages
are resolved across files whatever their order. GAP-003, GAP-004: it names its output by
cutting the input path at the first dot, so it is given a bare directory name and run from the
directory that holds it.
"""

import argparse
import shutil
import sys
from pathlib import Path

import sysml_pilot

LIBRARIES = ("Kernel Libraries", "Systems Library", "Domain Libraries")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--exporter", required=True)
    parser.add_argument("--library", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("files", nargs="+", help="<source>=<path in the model>")
    args = parser.parse_args()

    with sysml_pilot.work_directory() as work:
        work = Path(work)
        library = sysml_pilot.unpack_library(args.library, work)
        for pair in args.files:
            source, destination = pair.split("=", 1)
            target = work / "model" / destination
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
        exporter = str(Path(args.exporter).resolve())
        output, finished = sysml_pilot.run(
            [exporter, "-l", str(library), "model", *LIBRARIES], cwd=work
        )
        produced = work / "model.json"
        if not finished or not produced.is_file():
            print(sysml_pilot.quiet(output), file=sys.stderr)
            print(
                "model_export: the pilot implementation did not produce the JSON",
                file=sys.stderr,
            )
            return 1
        shutil.copyfile(produced, args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
