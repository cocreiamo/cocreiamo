"""The map of the interfaces between components, and the runs of their contract tests.

  interfaces_check.py check [--root DIR]    every boundary is declared and has a contract test
  interfaces_check.py test [--root DIR]     run each provider's contract tests against its consumers

The map is one `catalog-info.yaml` in the folder of each component, in the Backstage descriptor
format: a `Component` with `providesApis`, `consumesApis` and `dependsOn`, and an `API` for each
interface a component provides. An API carries three annotations:

  cocreiamo.com/contract-test      the file of the test the provider runs for the interface
  cocreiamo.com/contract-command   the command that runs it, from the folder of the provider
  cocreiamo.com/contract           the contract file, when the contract is a file (a Pact)

A component that consumes an interface carries `cocreiamo.com/consumer-test`: the files, comma
separated, of the tests that its use of the interface is checked by.

`check` fails on a component with no descriptor, a reference to something undeclared, an API
without a contract test that exists, a consumed API without a command to run it and a consumer
without a test of its own. The components are discovered from the monorepo configuration, never
listed here. `test` runs the command of every API that has a consumer; it needs the tools of the
providers and is meant for a schedule. Standard library and PyYAML.
"""

import argparse
import subprocess
import sys
import tomllib
from pathlib import Path

import yaml

CATALOG = "catalog-info.yaml"
NOT_COMPONENTS = {"shared", "architecture", "anima"}
TEST = "cocreiamo.com/contract-test"
COMMAND = "cocreiamo.com/contract-command"
CONTRACT = "cocreiamo.com/contract"
CONSUMER_TEST = "cocreiamo.com/consumer-test"


def components_of(root):
    """The folders that are components: the config roots of the monorepo that are not the
    standards, the architecture or the frozen product."""
    config = tomllib.loads((Path(root) / "mise.toml").read_text())
    return sorted(
        c for c in config["monorepo"]["config_roots"] if c not in NOT_COMPONENTS
    )


def name_of(reference):
    """`api:default/x`, `component:default/x` and `x` all name x."""
    return str(reference).rsplit("/", 1)[-1]


def read_catalog(root, folders):
    """({component: (folder, spec, metadata)}, {api: (folder, metadata)}, faults)."""
    components, apis, faults = {}, {}, []
    for folder in folders:
        path = Path(root) / folder / CATALOG
        if not path.is_file():
            faults.append(
                f"{folder}: no {CATALOG}; declare the component and its interfaces"
            )
            continue
        found = False
        for entity in yaml.safe_load_all(path.read_text()):
            kind, meta = (
                (entity or {}).get("kind"),
                (entity or {}).get("metadata") or {},
            )
            name = meta.get("name")
            if not name:
                faults.append(f"{folder}/{CATALOG}: an entity with no metadata.name")
            elif kind == "Component":
                found = True
                components[name] = (folder, entity.get("spec") or {}, meta)
            elif kind == "API":
                apis[name] = (folder, meta)
            else:
                faults.append(
                    f"{folder}/{CATALOG}: {name}: kind {kind} is not Component or API"
                )
        if not found:
            faults.append(f"{folder}/{CATALOG}: declares no Component")
    return components, apis, faults


def faults_of(root, folders):
    """Every fault of the map of the interfaces under root."""
    components, apis, faults = read_catalog(root, folders)
    provided = {}
    for name, (folder, spec, _meta) in components.items():
        for api in map(name_of, spec.get("providesApis") or []):
            provided.setdefault(api, []).append(name)
            if api not in apis:
                faults.append(
                    f"{folder}: {name} provides {api}, which no API entity declares"
                )
            elif apis[api][0] != folder:
                faults.append(
                    f"{folder}: {name} provides {api}, declared in {apis[api][0]}"
                )
        for dependency in map(name_of, spec.get("dependsOn") or []):
            if dependency not in components:
                faults.append(
                    f"{folder}: {name} depends on {dependency}, which no component declares"
                )
    consumers = {}
    for name, (folder, spec, meta) in components.items():
        used = list(map(name_of, spec.get("consumesApis") or []))
        for api in used:
            consumers.setdefault(api, []).append(name)
            if api not in provided:
                faults.append(
                    f"{folder}: {name} consumes {api}, which no component provides"
                )
        tests = [
            t.strip()
            for t in (meta.get("annotations") or {}).get(CONSUMER_TEST, "").split(",")
            if t.strip()
        ]
        if used and not tests:
            faults.append(
                f"{folder}: {name} consumes {', '.join(used)} and names no {CONSUMER_TEST}"
            )
        faults += [
            f"{folder}: {name}: the consumer test {t} does not exist"
            for t in tests
            if not (Path(root) / t).is_file()
        ]
    for api, (folder, meta) in apis.items():
        notes = meta.get("annotations") or {}
        if api not in provided:
            faults.append(f"{folder}: the API {api} is provided by no component")
        for key in (TEST, CONTRACT):
            if key in notes and not (Path(root) / notes[key]).is_file():
                faults.append(
                    f"{folder}: the API {api}: {key} {notes[key]} does not exist"
                )
        if TEST not in notes:
            faults.append(
                f"{folder}: the API {api} has no {TEST}; an interface without a contract test is undeclared"
            )
        if api in consumers and COMMAND not in notes:
            faults.append(
                f"{folder}: the API {api} has consumers and no {COMMAND}; the scheduled run cannot run it"
            )
    return faults


def commands_of(root, folders):
    """[(api, folder, command)] for each API with a consumer, from the map."""
    components, apis, _ = read_catalog(root, folders)
    used = {
        name_of(a)
        for _f, spec, _m in components.values()
        for a in spec.get("consumesApis") or []
    }
    return [
        (api, folder, meta["annotations"][COMMAND])
        for api, (folder, meta) in sorted(apis.items())
        if api in used and COMMAND in (meta.get("annotations") or {})
    ]


def run_contract_tests(root, folders, run=None):
    """Run each command; the faults name the interface whose provider's test failed."""
    run = run or (
        lambda command, cwd: (
            subprocess.run(command, shell=True, cwd=cwd, check=False).returncode
        )
    )
    faults = []
    for api, folder, command in commands_of(root, folders):
        print(f"{api}: {command} (in {folder})", flush=True)
        if run(command, Path(root) / folder):
            faults.append(
                f"{api}: the contract test of {folder} failed against its consumers: {command}"
            )
    return faults


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("action", choices=["check", "test"])
    parser.add_argument("--root", default=".")
    args = parser.parse_args(argv)
    root = Path(args.root).resolve()
    folders = components_of(root)
    faults = (
        faults_of(root, folders)
        if args.action == "check"
        else run_contract_tests(root, folders)
    )
    for fault in faults:
        print(fault, file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
