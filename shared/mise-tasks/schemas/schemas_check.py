"""Every configuration file that is not code has a schema, and matches it.

  schemas_check.py [--root DIR] [--no-validate]

The map is `shared/schemas/map.toml`: a list of `[[schema]]` tables, each with a `schema`
(a file of `shared/schemas/`) and the `files` it governs, as paths of the repository or
globs. The files that must be governed are discovered from the repository, never listed: the
`wrangler.jsonc` of every Worker, the plain JSON and YAML files at the top of
`infrastructure/` and the `writers.json` of a service. A discovered file that no entry
governs is a fault; an entry whose pattern matches nothing is a fault. An encrypted file
(`*.enc.yaml`) is never read, nor the configuration of a tool (a file whose name starts with a dot) nor a
descriptor of the interfaces, which `interfaces:check` reads.

The validator is `check-jsonschema`, which mise pins; a file with comments (`.jsonc`) is
given to it as plain JSON, comments and trailing commas removed. Standard library only.
"""

import argparse
import re
import subprocess
import sys
import tomllib
from pathlib import Path, PurePosixPath

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent)]

import tree_files

MAP = "shared/schemas/map.toml"
SCHEMAS = "shared/schemas"


def must_be_governed(path):
    """Whether a file of the repository is a configuration file that needs a schema."""
    parts = path.parts
    if (
        path.name.endswith(".enc.yaml")
        or path.name.startswith(".")
        or path.name == "catalog-info.yaml"
    ):
        return False
    if path.name == "wrangler.jsonc":
        return True
    if parts[0] == "infrastructure" and len(parts) == 2:
        return path.suffix in (".json", ".yaml")
    return parts[0] == "services" and len(parts) == 3 and path.name == "writers.json"


def governed_by(files, entries):
    """{file: schema} for the files each entry's patterns match, and the patterns that match none."""
    mapping, unmatched = {}, []
    for entry in entries:
        for pattern in entry["files"]:
            found = [f for f in files if PurePosixPath(f).full_match(pattern)]
            if not found:
                unmatched.append(pattern)
            for f in found:
                mapping.setdefault(f, entry["schema"])
    return mapping, unmatched


def faults_of(files, entries):
    """The faults of the map against the files of the repository."""
    mapping, unmatched = governed_by([str(f) for f in files], entries)
    faults = [
        f"{f}: a configuration file with no schema; add it to {MAP} with a schema in {SCHEMAS}/"
        for f in sorted(str(f) for f in files if must_be_governed(f))
        if f not in mapping
    ]
    faults += [f"{MAP}: the pattern {p} matches no file" for p in unmatched]
    return faults


def strip_jsonc(text):
    """The JSON of a document with `//` and `/* */` comments and trailing commas."""
    out, i, in_string = [], 0, False
    while i < len(text):
        c = text[i]
        if in_string:
            out.append(c)
            if c == "\\":
                out.append(text[i + 1])
                i += 1
            elif c == '"':
                in_string = False
        elif c == '"':
            in_string = True
            out.append(c)
        elif text.startswith("//", i):
            i = text.find("\n", i)
            i = len(text) if i < 0 else i - 1
        elif text.startswith("/*", i):
            i = text.index("*/", i) + 1
        else:
            out.append(c)
        i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(out))


def validate(root, mapping):
    """The faults the validator reports for each file against its schema."""
    faults = []
    for name, schema in sorted(mapping.items()):
        path = root / name
        command = ["check-jsonschema", "--schemafile", str(root / SCHEMAS / schema)]
        if path.suffix == ".jsonc":
            result = subprocess.run(
                [*command, "--default-filetype", "json", "-"],
                input=strip_jsonc(path.read_text()),
                capture_output=True,
                check=False,
                text=True,
            )
        else:
            result = subprocess.run(
                [*command, str(path)], capture_output=True, text=True, check=False
            )
        if result.returncode:
            detail = (result.stdout + result.stderr).strip().replace("\n", " | ")
            faults.append(f"{name}: does not match {schema}: {detail}")
    return faults


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", default=".")
    parser.add_argument("--no-validate", action="store_true")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve()
    entries = tomllib.loads((root / MAP).read_text())["schema"]
    files = tree_files.repository_files(root)
    faults = faults_of(files, entries)
    faults += [
        f"{MAP}: the schema {e['schema']} does not exist"
        for e in entries
        if not (root / SCHEMAS / e["schema"]).is_file()
    ]
    if not faults and not args.no_validate:
        mapping, _ = governed_by([str(f) for f in files], entries)
        faults = validate(root, mapping)
    for fault in faults:
        print(fault, file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
