"""Writes the inputs of the cells from the encrypted files of the layers they replace (ADR-0022).

  generate_inputs.py [--ref REF] [--root DIR]

The old files are read from a commit (`git show REF:path | sops decrypt`), so they may already
be deleted in the working tree. Every cell gets one `inputs.enc.yaml`, encrypted with the rule
of `.sops.yaml`; the inputs of the platform units that changed shape are rewritten too, and
the values only the platform knows go into `modules/platform-contract/contract.json`.

What is printed is counts and paths, never a value. What only the old states hold (the
identifiers of the custom domains and of the deployment policies, the registry namespace) is
read with the maintainer's own sign-in, by `terragrunt run -- show -json` of the old unit.
The decisions are functions of the data they are given; the readers and writers are passed in.
"""

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
CLIENT_UNITS = "tenants/freelance"
SITE_KEY = re.compile(r"^([a-z]+-[a-z]+)-[a-z0-9]+$")
ZONE_KEY = re.compile(r"^([a-z]+-[a-z]+)-[0-9]+$")


def codename_of(key):
    """The codename a key of the old files starts with: zone `<codename>-<number>`, site
    `<codename>-<name>`."""
    found = ZONE_KEY.match(key) or SITE_KEY.match(key)
    if not found:
        raise ValueError(f"a key that is not a codename: {key!r}")
    return found.group(1)


def zone_of_hostname(hostname, zones):
    for key, zone in zones.items():
        if hostname == zone["name"] or hostname.endswith("." + zone["name"]):
            return key
    raise ValueError("a site answers outside every zone")


def build(old, clients, ids):
    """(cells, platform, contract) from the old files.

    `old` is {name: decoded file}: dns, edge, email, sites, bootstrap, build_cache, and one
    `project:<codename>` for each unit of a client. `clients` is the set of codenames of the
    clients. `ids` is what only the old states hold: custom_domain and status_domain
    ({site key: id}), policy ({site key: id}), registry (the namespace)."""
    cells = {}

    def cell(codename):
        return cells.setdefault(codename, {})

    for key, zone in old["dns"]["zones"].items():
        cell(codename_of(key)).setdefault("zones", {})[key] = zone
    for key, record in old["dns"].get("records", {}).items():
        cell(codename_of(record["zone"])).setdefault("records", {})[key] = record
    for key, redirect in old["edge"].get("redirects", {}).items():
        cell(codename_of(key)).setdefault("redirects", {})[key] = redirect
    for key, rule in old["email"].get("catch_all", {}).items():
        cell(codename_of(key)).setdefault("catch_all", {})[key] = rule
    for key, domain in old["email"].get("sending", {}).items():
        cell(codename_of(key)).setdefault("sending", {})[key] = domain
    company = old["email"].get("company_sending")
    if company:
        cell(codename_of(company["zone"]))["company_sending"] = {
            "zone": company["zone"],
            "mail_from_label": company["mail_from_label"],
        }
    for key, site in old["sites"]["sites"].items():
        entry = dict(site)
        if key in ids.get("custom_domain", {}):
            entry["custom_domain_id"] = ids["custom_domain"][key]
        if key in ids.get("status_domain", {}):
            entry["status_domain_id"] = ids["status_domain"][key]
        if key in ids.get("policy", {}):
            entry["deployment_policy_id"] = ids["policy"][key]
        cell(codename_of(key)).setdefault("sites", {})[key] = entry
    folder = None
    for name, project in old.items():
        if not name.startswith("project:"):
            continue
        folder = folder or project["folder"]
        cell(name.split(":", 1)[1])["project"] = {
            "project_id": project["project_id"],
            "project_name": project["project_name"],
            "billing_account": project["billing_account"],
            "labels": project.get("labels", {}),
        }
    hostnames = [
        old["build_cache"]["hostname"],
        old["build_cache"]["credentials_hostname"],
    ]
    zones = {z["name"]: z["id"] for z in old["dns"]["zones"].values()}
    under = {
        name: zid
        for name, zid in zones.items()
        if any(h == name or h.endswith("." + name) for h in hostnames)
    }
    platform = {
        "email": {
            "budget_name": company["budget_name"] if company else "monthly",
            "contacts": old["bootstrap"]["contacts"],
        },
        "build-cache": {**old["build_cache"], "zones": under},
    }
    contract = {
        "account_id": old["dns"]["account_id"],
        "registry_namespace_id": ids.get("registry", ""),
        "sending_account": str(old["bootstrap"]["aws_account"]),
        "folder": str(folder or ""),
    }
    return cells, platform, contract


def cell_path(codename, clients):
    return Path("cells/clients" if codename in clients else "cells") / codename


# ---- What only a state holds ------------------------------------------------------


def ids_from_state(shows):
    """The identifiers in `tofu show -json` of the old units: {unit: document}."""
    ids = {"custom_domain": {}, "status_domain": {}, "policy": {}, "registry": ""}

    def resources(module):
        yield from module.get("resources", [])
        for child in module.get("child_modules", []):
            yield from resources(child)

    for unit, document in shows.items():
        root = (document.get("values") or {}).get("root_module", {})
        for resource in resources(root):
            kind, key = resource["type"], resource.get("index")
            identifier = resource["values"].get("id")
            if kind == "cloudflare_workers_custom_domain" and unit == "sites":
                ids["custom_domain"][key] = identifier
            elif kind == "cloudflare_workers_custom_domain" and unit == "status":
                ids["status_domain"][key] = identifier
            elif kind == "github_repository_environment_deployment_policy" and key:
                ids["policy"][key] = str(identifier).rsplit(":", 1)[-1]
            elif kind == "cloudflare_workers_kv_namespace":
                ids["registry"] = identifier
    return ids


# ---- The files --------------------------------------------------------------------


def run_git_sops(ref, path, root):
    shown = subprocess.run(
        ["git", "show", f"{ref}:{path}"], cwd=root, check=True, capture_output=True
    ).stdout
    clear = subprocess.run(
        [
            "sops",
            "decrypt",
            "--input-type",
            "yaml",
            "--output-type",
            "yaml",
            "/dev/stdin",
        ],
        input=shown,
        check=True,
        capture_output=True,
    ).stdout
    return yaml.safe_load(clear)


def encrypt_to(path, data, root):
    target = Path(root) / path
    target.parent.mkdir(parents=True, exist_ok=True)
    clear = yaml.safe_dump(data, sort_keys=True).encode()
    encrypted = subprocess.run(
        [
            "sops",
            "encrypt",
            "--filename-override",
            str(target),
            "--input-type",
            "yaml",
            "--output-type",
            "yaml",
            "/dev/stdin",
        ],
        input=clear,
        cwd=Path(root) / "infrastructure",
        check=True,
        capture_output=True,
    ).stdout
    target.write_bytes(encrypted)


def read_state(unit, root):
    shown = subprocess.run(
        [
            "terragrunt",
            "run",
            "--working-dir",
            unit,
            "--non-interactive",
            "--",
            "show",
            "-json",
        ],
        cwd=root,
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    return json.loads(shown[shown.index("{") :])


def run(root, ref, client_inputs, read, write, state):
    """The pure order of the work: read, build, write; returns the written paths."""
    old = {
        "dns": read(ref, "infrastructure/dns/inputs.enc.yaml"),
        "edge": read(ref, "infrastructure/edge/inputs.enc.yaml"),
        "email": read(ref, "infrastructure/email/inputs.enc.yaml"),
        "sites": read(ref, "infrastructure/sites/inputs.enc.yaml"),
        "bootstrap": read(ref, "infrastructure/bootstrap/inputs.enc.yaml"),
        "build_cache": read(ref, "infrastructure/build-cache/inputs.enc.yaml"),
    }
    clients = set()
    for path in client_inputs:
        codename = Path(path).parent.name
        clients.add(codename)
        old[f"project:{codename}"] = read(ref, path)
    ids = ids_from_state({unit: state(unit) for unit in ("sites", "status")})
    cells, platform, contract = build(old, clients, ids)
    written = []
    for codename, data in sorted(cells.items()):
        path = cell_path(codename, clients) / "inputs.enc.yaml"
        write(f"infrastructure/{path}", data, root)
        written.append(str(path))
    for unit, data in sorted(platform.items()):
        write(f"infrastructure/{unit}/inputs.enc.yaml", data, root)
        written.append(f"{unit}/inputs.enc.yaml")
    contract_file = (
        Path(root) / "infrastructure/modules/platform-contract/contract.json"
    )
    contract_file.write_text(json.dumps(contract, indent=2) + "\n")
    written.append("modules/platform-contract/contract.json")
    return written


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--ref", default="origin/main")
    parser.add_argument("--root", default=str(ROOT.parent))
    args = parser.parse_args(argv)
    listing = subprocess.run(
        [
            "git",
            "ls-tree",
            "-r",
            "--name-only",
            args.ref,
            f"infrastructure/{CLIENT_UNITS}",
        ],
        cwd=args.root,
        check=True,
        capture_output=True,
        text=True,
    ).stdout.split()
    client_inputs = [p for p in listing if p.endswith("inputs.enc.yaml")]
    reader = lambda ref, path: run_git_sops(ref, path, args.root)  # noqa: E731
    state = lambda unit: read_state(f"infrastructure/{unit}", args.root)  # noqa: E731
    written = run(args.root, args.ref, client_inputs, reader, encrypt_to, state)
    print(f"{len(written)} files written")
    for path in written:
        print(f"  {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
