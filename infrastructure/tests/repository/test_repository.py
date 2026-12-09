"""Verifications that need only the repository, not a cloud.

Each check is a function that returns the faults of what it is given, a test
that gives it the repository and a companion that gives it a violation.
"""

import copy
import json
import re
import subprocess
import sys
import tomllib
from datetime import date
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
COMMIT = re.compile(r"[0-9a-f]{40}")
DIGEST = re.compile(r"sha256:[0-9a-f]{64}")
EXACT_VERSION = re.compile(r"\d+\.\d+\.\d+")


def load_toml(name):
    return tomllib.loads((ROOT / name).read_text())


def load_root_toml(name):
    """A file of the root of the monorepo, which holds what spans the folders."""
    return tomllib.loads((ROOT.parent / name).read_text())


def repository_files(root=ROOT):
    """Files of the repository, tracked or not ignored."""
    out = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        cwd=root,
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    for name in filter(None, out.split("\0")):
        path = root / name
        if path.is_file() and not path.is_symlink():
            yield name, path


def texts():
    """{name: text} of the files of the repository that are text."""
    found = {}
    for name, path in repository_files():
        try:
            found[name] = path.read_text()
        except UnicodeDecodeError:
            continue
    # The work records of this folder live in the one backlog of the monorepo, work/ at the
    # root, marked `scope: infrastructure`; they are read here under their name in work/.
    for path in sorted((ROOT.parent / "work").glob("*.md")):
        text = path.read_text()
        if "\nscope: infrastructure\n" in text:
            found[f"work/{path.name}"] = text
    return found


def unit_files():
    """The OpenTofu files of the units, outside the cache."""
    return sorted(
        p for p in ROOT.rglob("*.tf") if not {".cache"} & set(p.relative_to(ROOT).parts)
    )


def run(command, cwd=ROOT):
    return subprocess.run(command, cwd=cwd, check=False, capture_output=True, text=True)


def throwaway_repository(path):
    subprocess.run(["git", "init", "-q", "-b", "main", str(path)], check=True)
    return [
        "git",
        "-c",
        "user.email=t@example.org",
        "-c",
        "user.name=t",
        "-c",
        "commit.gpgsign=false",
    ]


# ---- Every dependency is pinned -------------------------------------------


def tool_faults(tools, locked):
    faults = []
    for tool, version in tools.items():
        if not EXACT_VERSION.search(version):
            faults.append(f"{tool} = {version}: not an exact version")
        if not any(e["version"] == version for e in locked.get(tool, [])):
            faults.append(f"{tool} {version} is not in the lock file")
    return faults


def action_faults(name, text):
    return [
        f"{name}: {ref} is not a commit"
        for ref in re.findall(r"uses:\s*\S+@(\S+)", text)
        if not COMMIT.fullmatch(ref)
    ]


def container_faults(container):
    faults = []
    if not DIGEST.search(container["image"]):
        faults.append(f"{container['image']}: no digest")
    for feature, options in container["features"].items():
        if not DIGEST.search(feature):
            faults.append(f"{feature}: no digest")
        if not EXACT_VERSION.search(options["version"]):
            faults.append(f"{feature}: not an exact version")
    return faults


def unit_faults(name, files, lock):
    """`files` is {file name: text} of one unit; `lock` its lock file or None."""
    faults = []
    sources = set()
    for file, text in files.items():
        for version in re.findall(
            r'^\s*(?:required_)?version\s*=\s*"([^"]*)"', text, re.MULTILINE
        ):
            if not EXACT_VERSION.fullmatch(version):
                faults.append(f"{name}/{file}: {version} is not an exact version")
        sources |= set(re.findall(r'source\s*=\s*"([\w-]+/[\w-]+)"\n\s*version', text))
    if not sources:
        return faults
    if lock is None:
        return [*faults, f"{name}: no lock file"]
    faults += [
        f"{name}: {source} not locked"
        for source in sorted(sources)
        if f'/{source}"' not in lock
    ]
    if lock.count("hashes = [") != lock.count("provider "):
        faults.append(f"{name}: a provider is locked without its checksums")
    return faults


def required_faults(name, files, opentofu):
    """A unit that requires another version of OpenTofu than the one the
    repository pins runs nowhere: an update of the one without the other
    passes every check that plans nothing."""
    return [
        f"{name}/{file}: requires OpenTofu {version}, the repository pins {opentofu}"
        for file, text in files.items()
        for version in re.findall(r'required_version\s*=\s*"([^"]*)"', text)
        if version != opentofu
    ]


def units():
    """{unit: ({file name: text}, lock file or None)}."""
    found = {}
    for path in unit_files():
        directory = path.parent
        lock = directory / ".terraform.lock.hcl"
        files, _ = found.setdefault(
            str(directory.relative_to(ROOT)),
            ({}, lock.read_text() if lock.exists() else None),
        )
        files[path.name] = path.read_text()
    return found


def workflow_texts():
    return {
        path.name: path.read_text()
        for path in (ROOT.parent / ".github" / "workflows").glob("*.yml")
    }


def container():
    return json.loads((ROOT.parent / ".devcontainer" / "devcontainer.json").read_text())


def test_every_dependency_pinned():
    assert not tool_faults(
        load_toml("mise.toml")["tools"], load_toml("mise.lock")["tools"]
    )
    for name, text in workflow_texts().items():
        assert not action_faults(name, text)
    assert not container_faults(container())
    found = units()
    assert found, "no unit found"
    opentofu = load_toml("mise.toml")["tools"]["opentofu"]
    for name, (files, lock) in found.items():
        assert not unit_faults(name, files, lock)
        assert not required_faults(name, files, opentofu)


def test_every_dependency_pinned_detects_violation():
    tools = load_toml("mise.toml")["tools"]
    locked = load_toml("mise.lock")["tools"]
    tool = next(iter(tools))
    assert tool_faults({**tools, tool: "latest"}, locked)
    assert tool_faults(tools, {k: v for k, v in locked.items() if k != tool})

    # A workflow that only calls a reusable one of this repository pins nothing to unpin.
    name, text = next(
        (name, text)
        for name, text in sorted(workflow_texts().items())
        if COMMIT.search(text)
    )
    assert action_faults(name, COMMIT.sub("v1", text, count=1))

    loose = container()
    loose["image"] = loose["image"].split("@")[0]
    assert container_faults(loose)

    name, (files, lock) = next(
        (name, unit) for name, unit in units().items() if unit[1] is not None
    )
    assert unit_faults(name, files, None)
    assert unit_faults(name, files, lock.replace("hashes = [", "", 1))
    assert unit_faults(name, files, "")
    name, (files, _) = next(
        (name, unit) for name, unit in units().items() if "versions.tf" in unit[0]
    )
    assert required_faults(name, files, "0.0.0")
    assert unit_faults(name, {"versions.tf": 'required_version = ">= 1.0"\n'}, lock)


# ---- Every file is licensed -----------------------------------------------


def test_every_file_licensed():
    result = run(["reuse", "lint"])
    assert result.returncode == 0, result.stdout + result.stderr


def test_every_file_licensed_detects_violation(tmp_path):
    throwaway_repository(tmp_path)
    (tmp_path / "unlicensed.txt").write_text("no licence is stated for this file\n")
    result = run(["reuse", "--root", str(tmp_path), "lint"])
    assert result.returncode != 0
    assert "unlicensed.txt" in result.stdout + result.stderr


# ---- Every gap is registered ----------------------------------------------

GAP_RECORD = re.compile(r"^\d{4}-\d{2}-\d{2}-gap-(\d{3})-[a-z0-9-]+$")
GAP_SECTIONS = ("Description", "Evidence", "Log")
GAP_EVIDENCE = (
    "Component",
    "Version",
    "Impact",
    "Workaround",
    "Upstream",
    "Closed when",
)


def gap_records(files):
    """{GAP-nnn: (stem, text)} of the problem reports named gap-nnn in work/."""
    found = {}
    for name, text in files.items():
        parts = name.split("/")
        if parts[0] != "work" or len(parts) != 2 or not name.endswith(".md"):
            continue
        stem = parts[1].removesuffix(".md")
        named = GAP_RECORD.match(stem)
        if named:
            found[f"GAP-{named[1]}"] = (stem, text)
    return found


def front_matter_list(text, key):
    match = re.search(rf"^{key}: \[(.*)\]$", text, re.MULTILINE)
    return re.findall(r'"([^"]*)"', match[1]) if match else []


def gap_faults(files):
    """`files` is {name: text} of the repository."""
    faults = []
    records = gap_records(files)
    ids = sorted(records)
    if ids != [f"GAP-{n:03d}" for n in range(1, len(ids) + 1)]:
        faults.append("the ids are not unique and sequential")
    for gap, (stem, text) in records.items():
        if not re.search(r"^type: problem-report$", text, re.MULTILINE):
            faults.append(f"{stem}: not a problem report")
        if not re.search(r"^state: (open|done|dropped)$", text, re.MULTILINE):
            faults.append(f"{stem}: state is neither open, done nor dropped")
        for section in GAP_SECTIONS:
            if f"\n## {section}\n" not in text:
                faults.append(f"{stem}: missing section {section}")
        for field in GAP_EVIDENCE:
            if not re.search(rf"^- {field}: \S", text, re.MULTILINE):
                faults.append(f"{stem}: field {field} is missing or empty")

    # Every GAP-nnn written in a file is a registered record.
    mentions = {
        name: set(re.findall(r"GAP-\d{3}", text))
        for name, text in files.items()
        if not name.startswith("work/")
    }
    for name, found in mentions.items():
        if found - set(ids):
            faults.append(f"{name}: {sorted(found - set(ids))} not in work/")

    # A workaround that is a repository path (the record's `touches`) names its code.
    for gap, (stem, text) in records.items():
        for path in front_matter_list(text, "touches"):
            if path not in files:
                faults.append(f"{stem}: {path} is not a file")
            elif gap not in mentions[path]:
                faults.append(f"{path} does not name {gap}")
    return faults


def test_every_gap_registered():
    assert not gap_faults(texts())


def test_every_gap_registered_detects_violation():
    files = texts()
    records = gap_records(files)
    first = records["GAP-001"][0]
    # Put together here, so that this file names no gap that does not exist.
    unknown = f"GAP-{len(records) + 900:03d}"
    without = {k: v for k, v in files.items() if k != f"work/{first}.md"}
    assert gap_faults(without)
    emptied = {
        **files,
        f"work/{first}.md": files[f"work/{first}.md"].replace(
            "- Impact: ", "- Impact:"
        ),
    }
    assert gap_faults(emptied)
    assert gap_faults({**files, "new.tf": f"# {unknown}: not registered\n"})
    by_path = next(
        (g, p)
        for g, (_, text) in records.items()
        for p in front_matter_list(text, "touches")
        if p in files
    )
    assert gap_faults({**files, by_path[1]: "no id here\n"})
    assert gap_faults({k: v for k, v in files.items() if k != by_path[1]})


# ---- Generated files are current ------------------------------------------


def read_or_none(name):
    path = ROOT / name
    return path.read_text() if path.exists() else None


def test_generated_files_current():
    result = run([str(ROOT / "mise-tasks" / "generate" / "check")])
    assert result.returncode == 0, result.stdout + result.stderr


def test_generated_files_current_detects_violation():
    sys.path.insert(0, str(ROOT / "mise-tasks" / "generate"))
    import generators

    outputs = generators.outputs()
    assert generators.stale(outputs, read_or_none) == []
    name = next(iter(outputs))
    assert generators.stale(outputs, lambda _: None) == list(outputs)
    assert generators.stale({**outputs, name: outputs[name] + "x"}, read_or_none) == [
        name
    ]


# ---- No name of a tenant in clear -----------------------------------------

CODENAME = re.compile(r"[a-z]+-[a-z]+")
# The one name that cannot be hidden: it is in the address of the repository (ADR-0011).
ORGANIZATION = "cocreiamo"
OTHER_KEYS = ("age", "pgp", "kms", "azure_kv", "hc_vault")


def leaves(value):
    if isinstance(value, dict):
        for item in value.values():
            yield from leaves(item)
    elif isinstance(value, list):
        for item in value:
            yield from leaves(item)
    else:
        yield value


def tenant_map():
    return yaml.safe_load((ROOT / "tenants.enc.yaml").read_text())


def sops_rules():
    return yaml.safe_load((ROOT / ".sops.yaml").read_text())["creation_rules"]


def rule_faults(rules):
    # A rule with another kind of key would let a file be read with a key
    # kept outside the key service.
    return [
        f"a rule has fields other than a path and a key of the key service: {rule}"
        for rule in rules
        if set(rule) != {"path_regex", "gcp_kms"}
    ]


def encrypted_faults(name, content, rules):
    """Faults of one encrypted file, given as it is stored."""
    content = dict(content)
    metadata = content.pop("sops", {})
    matching = [r for r in rules if re.search(r["path_regex"], name)]
    if not matching:
        return [f"{name}: no rule gives it a key"]
    faults = []
    keys = {k["resource_id"] for k in metadata.get("gcp_kms") or []}
    if keys != {matching[0]["gcp_kms"]}:
        faults.append(f"{name}: not encrypted with the key of its rule alone")
    faults += [
        f"{name}: also encrypted with {other}"
        for other in OTHER_KEYS
        if metadata.get(other)
    ]
    if not all(str(leaf).startswith("ENC[") for leaf in leaves(content)):
        faults.append(f"{name}: a value in clear")
    return faults


def codename_faults(tenants):
    names = [name for name in tenants if name != "sops"]
    return [
        f"{name} is not a codename" for name in names if not CODENAME.fullmatch(name)
    ] + ([] if names else ["no tenant in the map"])


def names_in_clear(names, files):
    """{file: how many of `names` it holds}, never which."""
    names = {n.lower() for n in names if ORGANIZATION not in n.lower()}
    found = {}
    for name, text in files.items():
        hits = sum(1 for n in names if n in text.lower())
        if hits:
            found[name] = hits
    return found


def test_no_client_name_in_clear():
    rules = sops_rules()
    assert not rule_faults(rules)
    tenants = tenant_map()
    assert not codename_faults(tenants)
    assert not encrypted_faults("tenants.enc.yaml", tenants, rules)

    # Where the map can be decrypted, no real name appears in any other file.
    decrypted = run(["sops", "decrypt", str(ROOT / "tenants.enc.yaml")])
    if decrypted.returncode != 0:
        return
    names = {str(leaf) for leaf in leaves(yaml.safe_load(decrypted.stdout))}
    found = names_in_clear(names, texts())
    assert not found, f"real names of tenants in clear (file: how many): {found}"


def test_no_client_name_in_clear_detects_violation():
    rules = sops_rules()
    assert rule_faults([*rules, {"path_regex": "x", "age": "a key held by a person"}])
    tenants = tenant_map()
    assert codename_faults({"sops": tenants["sops"]})
    assert codename_faults({**tenants, "A Real Name": {}})
    codename = next(name for name in tenants if name != "sops")
    assert encrypted_faults(
        "tenants.enc.yaml", {**tenants, codename: {"name": "in clear"}}, rules
    )
    assert names_in_clear(
        {"Example Tenant", "Cocreiamo itself"},
        {"a.md": "for example tenant only", "b.md": "of cocreiamo itself"},
    ) == {"a.md": 1}


# ---- No secret in clear in the repository ---------------------------------


def encrypted_files():
    return sorted(
        (name, path) for name, path in repository_files() if name.endswith(".enc.yaml")
    )


def scan(root):
    # The configuration of the monorepo root: the default rules and one generated file allowed.
    config = str(ROOT.parent / ".gitleaks.toml")
    return run(
        ["gitleaks", "git", "--no-banner", "--redact", "--config", config], cwd=root
    )


def test_no_secret_in_clear_in_repository():
    rules = sops_rules()
    files = encrypted_files()
    assert files, "no encrypted file found"
    for name, path in files:
        assert not encrypted_faults(name, yaml.safe_load(path.read_text()), rules)

    # Nothing that looks like a secret in any commit.
    result = scan(ROOT)
    assert result.returncode == 0, result.stdout + result.stderr


def test_no_secret_in_clear_in_repository_detects_violation(tmp_path):
    rules = sops_rules()
    name, path = encrypted_files()[0]
    content = yaml.safe_load(path.read_text())
    assert encrypted_faults("somewhere/else.enc.yaml", content, rules)
    assert encrypted_faults(name, {**content, "added": "in clear"}, rules)
    held = copy.deepcopy(content)
    held["sops"]["age"] = [{"recipient": "a key held by a person"}]
    assert encrypted_faults(name, held, rules)
    moved = copy.deepcopy(content)
    moved["sops"]["gcp_kms"][0]["resource_id"] = "another key"
    assert encrypted_faults(name, moved, rules)

    # A made-up key, put together here so that this file holds none.
    git = throwaway_repository(tmp_path)
    body = "\n".join(
        ["MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC7VJTUt9Us8cKj"] * 4
    )
    made_up = (
        f"-----BEGIN {'PRIVATE'} KEY-----\n{body}\n-----END {'PRIVATE'} KEY-----\n"
    )
    (tmp_path / "key.pem").write_text(made_up)
    subprocess.run([*git, "add", "-A"], cwd=tmp_path, check=True)
    subprocess.run([*git, "commit", "-q", "-m", "x"], cwd=tmp_path, check=True)
    assert scan(tmp_path).returncode != 0


# ---- The registers can be read --------------------------------------------


def deadline_faults(entries, codenames):
    faults = [] if entries else ["no deadline"]
    for entry in entries:
        if (
            not {"what", "expires", "renew"}
            <= set(entry)
            <= {
                "what",
                "expires",
                "renew",
                "tenant",
            }
        ):
            faults.append(f"{entry.get('what')}: a field is missing or unknown")
        if not isinstance(entry.get("expires"), date):
            faults.append(f"{entry.get('what')}: expires is not a date")
        if "tenant" in entry and entry["tenant"] not in codenames:
            faults.append(f"{entry.get('what')}: not the codename of a tenant")
    dates = [e["expires"] for e in entries if isinstance(e.get("expires"), date)]
    if dates != sorted(dates):
        faults.append("the deadlines are not listed by date")
    return faults


def deadlines():
    return yaml.safe_load((ROOT / "deadlines.yaml").read_text())


def test_deadlines_register_well_formed():
    """The register of R36 can be read: R36 itself is verified by the pipeline."""
    assert not deadline_faults(deadlines(), set(tenant_map()) - {"sops"})


def test_deadlines_register_well_formed_detects_violation():
    entries = deadlines()
    codenames = set(tenant_map()) - {"sops"}
    first = entries[0]
    assert deadline_faults([], codenames)
    assert deadline_faults([{**first, "expires": "soon"}], codenames)
    assert deadline_faults([{**first, "tenant": "A Real Name"}], codenames)
    assert deadline_faults(
        [{k: v for k, v in first.items() if k != "renew"}], codenames
    )
    assert deadline_faults(
        [
            {**first, "expires": date(2999, 1, 1)},
            {**first, "expires": date(2998, 1, 1)},
        ],
        codenames,
    )


RESTORE_RUNBOOK = (
    ROOT.parent / "architecture" / "runbooks" / "restoring-the-status-database.md"
)


def restore_faults(runbook, entries, window_seconds):
    """What a restore of the history of the status pages lacks: commands that name the
    database, the window the model holds, and a drill in the register of deadlines."""
    faults = []
    for command in ("time-travel info status", "time-travel restore status"):
        if f"d1 {command}" not in runbook:
            faults.append(f"the runbook does not give `wrangler d1 {command}`")
    days = window_seconds // 86400
    if f"{days} days" not in runbook:
        faults.append(f"the runbook does not say the window of {days} days")
    if not any(
        "restore drill of the status database" in e.get("what", "") for e in entries
    ):
        faults.append("no restore drill among the deadlines")
    return faults


def test_the_status_history_is_restorable():
    from test_budgets import thresholds

    held = thresholds()["theStatusHistoryIsRestorable"]["minRestoreWindowSeconds"]
    assert held[1] in ("s", "SI::s"), held
    assert not restore_faults(RESTORE_RUNBOOK.read_text(), deadlines(), int(held[0]))


def test_the_status_history_is_restorable_detects_violation():
    runbook = RESTORE_RUNBOOK.read_text()
    entries = deadlines()
    assert restore_faults("", entries, 7 * 86400)
    assert restore_faults(runbook, [], 7 * 86400)
    assert restore_faults(runbook, entries, 14 * 86400)
    assert restore_faults(
        runbook.replace("restore status", "restore other"), entries, 7 * 86400
    )


HAND_FIELDS = {
    "what",
    "why",
    "provider",
    "where_set",
    "owner_role",
    "api",
    "status",
    "next_check",
    "exit",
}
WORK_RECORD = re.compile(r"work/[\w.-]+\.md")


def record_state(name):
    """The state line of a work record of the monorepo, or None when it does not exist."""
    path = ROOT.parent / name
    if not path.exists():
        return None
    found = re.search(r"^state:\s*(\S+)", path.read_text(), re.MULTILINE)
    return found.group(1).strip("\"'") if found else "unknown"


def by_hand_faults(register, state=record_state):
    faults = [] if register else ["the register is empty"]
    for section, entries in (register or {}).items():
        if not entries:
            faults.append(f"{section}: empty")
        for entry in entries or []:
            if section == "not_adopted":
                if set(entry) != {"what", "why"} or not (
                    entry["what"] and entry["why"]
                ):
                    faults.append(f"{section}: an entry does not say what and why")
                continue
            name = str(entry.get("what", ""))[:50]
            if set(entry) != HAND_FIELDS or not all(entry.values()):
                faults.append(
                    f"{section}: {name}: the fields are not exactly {sorted(HAND_FIELDS)}"
                )
                continue
            if not re.match(r"^(none|when|work): \S", entry["exit"]):
                faults.append(
                    f"{section}: {name}: exit is not none, when or work with a text"
                )
            for record in WORK_RECORD.findall(entry["exit"]):
                found = state(record)
                if found is None:
                    faults.append(
                        f"{section}: {name}: exit names {record}, which does not exist"
                    )
                elif found in ("closed", "done", "resolved"):
                    faults.append(
                        f"{section}: {name}: exit names {record}, which is closed"
                    )
            if entry["exit"].startswith("work: ") and not WORK_RECORD.search(
                entry["exit"]
            ):
                faults.append(
                    f"{section}: {name}: exit says work and names no work record"
                )
    return faults


def by_hand():
    return yaml.safe_load((ROOT / "configured-by-hand.yaml").read_text())


def test_by_hand_register_well_formed():
    """The register of R35 can be read: every entry says what and why, and how it leaves."""
    assert not by_hand_faults(by_hand())


def test_by_hand_register_well_formed_detects_violation():
    register = by_hand()
    section = next(iter(register))
    assert by_hand_faults({})
    assert by_hand_faults({**register, section: []})
    assert by_hand_faults({**register, section: [{"what": "a setting"}]})
    assert by_hand_faults({**register, section: [{"what": "a setting", "why": ""}]})
    entry = register[section][0]
    assert not by_hand_faults({section: [entry]})
    assert by_hand_faults({section: [{k: v for k, v in entry.items() if k != "exit"}]})
    assert by_hand_faults({section: [{**entry, "exit": "someday"}]})
    assert by_hand_faults(
        {section: [{**entry, "exit": "work: work/no-such-record.md"}]}
    )
    assert by_hand_faults({section: [{**entry, "exit": "work: later"}]})
    gap = "work/2026-11-28-gap-008-healthchecks-read-key-cannot-read-a-check.md"
    assert not by_hand_faults({section: [{**entry, "exit": f"when: {gap} closes"}]})
    assert by_hand_faults(
        {section: [{**entry, "exit": f"when: {gap} closes"}]}, state=lambda _: "closed"
    )


# ---- The state store and the keys cannot be removed -----------------------

PROTECTED = {"google_storage_bucket", "google_kms_crypto_key", "google_project"}
BLOCK = re.compile(r'^resource "(\w+)" "(\w+)" \{\n(.*?)^\}', re.MULTILINE | re.DOTALL)


def removable_faults(files):
    """`files` is {name: text} of the OpenTofu files.

    OpenTofu refuses a plan that destroys a resource marked `prevent_destroy`,
    and the mark cannot be read from a plan: it is read from the code. The
    project also carries a lien, which the platform itself enforces.
    """
    faults = []
    found = set()
    liens = []
    for name, text in files.items():
        for kind, resource, body in BLOCK.findall(text):
            if kind == "google_resource_manager_lien":
                liens.append(body)
            if kind not in PROTECTED:
                continue
            found.add(kind)
            if not re.search(r"^\s*prevent_destroy\s*=\s*true$", body, re.MULTILINE):
                faults.append(f"{name}: {kind}.{resource} can be destroyed")
    faults += [f"{kind}: described by no unit" for kind in sorted(PROTECTED - found)]
    if not any("resourcemanager.projects.delete" in body for body in liens):
        faults.append("no lien forbids deleting the project")
    return faults


def unit_texts():
    return {str(p.relative_to(ROOT)): p.read_text() for p in unit_files()}


def test_state_store_and_keys_not_removable():
    assert not removable_faults(unit_texts())


def test_state_store_and_keys_not_removable_detects_violation():
    files = unit_texts()
    mark = re.compile(r"^\s*prevent_destroy\s*=\s*true$", re.MULTILINE)
    for kind in sorted(PROTECTED):
        name = next(n for n, t in files.items() if f'resource "{kind}"' in t)
        assert removable_faults({**files, name: mark.sub("", files[name])}), kind
    name = next(n for n, t in files.items() if "google_resource_manager_lien" in t)
    assert removable_faults(
        {**files, name: files[name].replace("resourcemanager.projects.delete", "x")}
    )
    assert removable_faults({k: v for k, v in files.items() if k != name})


# ---- The procedures are written -------------------------------------------

# The procedure of each case the requirement names, and what it must tell to do.
PROCEDURES = {
    "bootstrap.md": "mise run bootstrap",
    "secrets.md": "mise run secrets:set",
    "state.md": "mise run pipeline:plan",
    "leaked-credential.md": "secrets.md",
}


def procedure_faults(runbooks, tasks):
    """`runbooks` is {file name: text}; `tasks` the names of the tasks that exist."""
    faults = []
    for name, mention in PROCEDURES.items():
        if mention not in runbooks.get(name, ""):
            faults.append(f"{name} does not mention {mention}")
    for name, text in runbooks.items():
        faults += [
            f"{name}: no task {task}"
            for task in re.findall(r"mise run ([a-z:-]+)", text)
            if task not in tasks
        ]
    return faults


def runbooks():
    return {p.name: p.read_text() for p in (ROOT / "docs" / "runbooks").glob("*.md")}


def tasks():
    listed = subprocess.run(
        ["mise", "tasks", "--json"],
        cwd=ROOT,
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    # In a monorepo mise names a task `//<folder>:<task>`; the tasks of this folder lose that prefix.
    names = set()
    for task in json.loads(listed):
        name = task["name"]
        if name.startswith("//"):
            folder, _, name = name[2:].partition(":")
            if folder != "infrastructure":
                continue
        names.add(name)
    return names


def test_procedures_written():
    assert not procedure_faults(runbooks(), tasks())


def test_procedures_written_detects_violation():
    written, known = runbooks(), tasks()
    assert procedure_faults(
        {k: v for k, v in written.items() if k != "state.md"}, known
    )
    assert procedure_faults({**written, "secrets.md": "ask the maintainer\n"}, known)
    assert procedure_faults({**written, "new.md": "mise run no-such-task\n"}, known)
    assert procedure_faults(written, known - {"bootstrap"})


def test_map_of_the_platform_complete():
    import generators

    chart = tomllib.loads((ROOT / "architecture.toml").read_text())
    faults = generators.map_faults(
        chart,
        generators.units(),
        generators.protected_repositories(),
        generators.handed_repositories(),
    )
    assert not faults, faults


def test_map_of_the_platform_complete_detects_violation():
    import generators

    chart = tomllib.loads((ROOT / "architecture.toml").read_text())
    units, repositories, handed = (
        generators.units(),
        generators.protected_repositories(),
        generators.handed_repositories(),
    )
    assert generators.map_faults(chart, [*units, "a-new-unit"], repositories, handed)
    assert generators.map_faults(
        chart, units, [*repositories, "a-new-repository"], handed
    )
    assert generators.map_faults(
        chart, units, repositories, [*handed, "a-new-repository"]
    )
    dangling = {
        **chart,
        "edges": [
            *chart["edges"],
            {"from": "repo:infrastructure", "to": "repo:nowhere", "what": "x"},
        ],
    }
    assert generators.map_faults(dangling, units, repositories, handed)


def test_inventory_of_production_is_generated():
    import generators

    chart = tomllib.loads((ROOT / "architecture.toml").read_text())
    assert not generators.inventory_faults(chart)
    text = generators.inventory()
    assert "## Accounts" in text and "## Artefacts" in text
    assert "docs/inventory.md" not in generators.outputs()
    assert not (ROOT / "docs" / "inventory.md").exists(), (
        "the inventory is printed by mise run inventory:show; remove the file"
    )


def test_inventory_of_production_is_generated_detects_violation():
    import generators

    chart = tomllib.loads((ROOT / "architecture.toml").read_text())
    assert generators.inventory_faults({**chart, "accounts": {}})
    assert generators.inventory_faults({**chart, "artefacts": {}})
    assert generators.inventory_faults({**chart, "accounts": {"a": "too short"}})
    assert generators.inventory_faults({**chart, "nodes": {"person:a": "A person"}})


# ---- Merge settings: a merged branch is deleted, auto-merge is allowed ------


def merge_setting_faults(settings, setting):
    """`settings` is {repository: {name: value}}: every repository declares
    `setting` and sets it on."""
    return [
        f"{repository}: {setting} is not true"
        for repository, declared in sorted(settings.items())
        if declared.get(setting) is not True
    ]


def declared_merge_settings():
    return json.loads((ROOT / "repositories.json").read_text())


def test_the_branch_of_a_merged_pull_request_is_deleted():
    settings = declared_merge_settings()
    assert settings, "no repository is declared"
    assert not merge_setting_faults(settings, "delete_branch_on_merge")


def test_the_branch_of_a_merged_pull_request_is_deleted_detects_violation():
    settings = declared_merge_settings()
    name = next(iter(settings))
    off = {**settings, name: {**settings[name], "delete_branch_on_merge": False}}
    assert merge_setting_faults(off, "delete_branch_on_merge")
    assert merge_setting_faults({name: {}}, "delete_branch_on_merge")


def test_auto_merge_is_allowed_on_every_repository():
    settings = declared_merge_settings()
    assert settings, "no repository is declared"
    assert not merge_setting_faults(settings, "allow_auto_merge")


def test_auto_merge_is_allowed_on_every_repository_detects_violation():
    settings = declared_merge_settings()
    name = next(iter(settings))
    off = {**settings, name: {**settings[name], "allow_auto_merge": False}}
    assert merge_setting_faults(off, "allow_auto_merge")
    assert merge_setting_faults({name: {}}, "allow_auto_merge")


# ---- The repository keeps no issues ----------------------------------------------

ISSUE_USE = re.compile(
    r"(^|[\s:])issues:\s*(read|write)|permission-issues|gh\s+issue|gh\s+api\s+\S*/issues",
    re.MULTILINE,
)


def issue_faults(settings, texts, renovate):
    """`settings` is the declared settings of the repository, `texts` {file name: text} of
    the workflows and tasks, `renovate` the global configuration of the dependency tool:
    issues are off, nothing uses one, and the tool keeps no dashboard."""
    faults = []
    if settings.get("has_issues") is not False:
        faults.append("the declared settings do not turn issues off")
    faults += [
        f"{name}: uses issues"
        for name, text in sorted(texts.items())
        if ISSUE_USE.search(text)
    ]
    if renovate.get("dependencyDashboard") is not False:
        faults.append("the dependency dashboard is not off")
    if renovate.get("force", {}).get("dependencyDashboard") is not False:
        faults.append("the dependency dashboard is not forced off for every repository")
    return faults


def issue_texts():
    paths = [*(ROOT.parent / ".github" / "workflows").glob("*.yml")]
    paths += [
        p
        for p in (ROOT / "mise-tasks").rglob("*")
        if p.is_file() and p.suffix != ".pyc"
    ]
    return {
        str(p.relative_to(ROOT if ROOT in p.parents else ROOT.parent)): p.read_text()
        for p in paths
    }


def test_the_repository_keeps_no_issues():
    settings = declared_merge_settings()["cocreiamo"]
    renovate = json.loads(
        (ROOT.parent / ".github" / "renovate-global.json").read_text()
    )
    assert not issue_faults(settings, issue_texts(), renovate)


def test_the_repository_keeps_no_issues_detects_violation():
    settings = declared_merge_settings()["cocreiamo"]
    renovate = json.loads(
        (ROOT.parent / ".github" / "renovate-global.json").read_text()
    )
    texts = issue_texts()
    assert issue_faults({**settings, "has_issues": True}, texts, renovate)
    assert issue_faults({}, texts, renovate)
    assert issue_faults(
        settings, {**texts, "w.yml": "permissions:\n  issues: write\n"}, renovate
    )
    assert issue_faults(
        settings, {**texts, "w.yml": "permission-issues: write\n"}, renovate
    )
    assert issue_faults(
        settings, {**texts, "t": "gh issue create --title x\n"}, renovate
    )
    assert issue_faults(settings, texts, {**renovate, "dependencyDashboard": True})
    assert issue_faults(
        settings, texts, {k: v for k, v in renovate.items() if k != "force"}
    )


# ---- The repository is licensed under AGPL-3.0-only ----------------------------


def covers_folder(annotation):
    """The annotation of the root REUSE.toml that covers this folder, whole."""
    paths = annotation.get("path")
    paths = [paths] if isinstance(paths, str) else paths
    return "**" in paths or "infrastructure/**" in paths


def licence_faults(annotations, licence_files):
    """`annotations` is the `annotations` table of REUSE.toml; `licence_files`
    the names in LICENSES/: the annotation that covers every file gives the
    one licence, and its text is kept with the repository."""
    default = [a for a in annotations if covers_folder(a)]
    faults = []
    if len(default) != 1:
        faults.append("no single annotation covers every file")
    elif default[0].get("SPDX-License-Identifier") != "AGPL-3.0-only":
        faults.append("the default licence is not AGPL-3.0-only")
    if "AGPL-3.0-only.txt" not in licence_files:
        faults.append("LICENSES/AGPL-3.0-only.txt is missing")
    return faults


def test_the_repository_is_licensed_under_agpl_3_0_only():
    annotations = load_root_toml("REUSE.toml")["annotations"]
    files = {p.name for p in (ROOT.parent / "LICENSES").iterdir()}
    assert not licence_faults(annotations, files)


def test_the_repository_is_licensed_under_agpl_3_0_only_detects_violation():
    annotations = load_root_toml("REUSE.toml")["annotations"]
    files = {p.name for p in (ROOT.parent / "LICENSES").iterdir()}
    other = [
        {**a, "SPDX-License-Identifier": "Apache-2.0"} if covers_folder(a) else a
        for a in annotations
    ]
    assert licence_faults(other, files)
    assert licence_faults(annotations, files - {"AGPL-3.0-only.txt"})
    assert licence_faults([a for a in annotations if not covers_folder(a)], files)


# ---- The repositories the code creates ---------------------------------------


def created_repository_faults(name, settings, nodes, updates, creation):
    """Where a repository the code creates must be named: its merge settings,
    the map of the platform, the repositories the updates tool covers, and the
    creation itself (empty, never destroyed by a plan)."""
    faults = []
    if name not in settings:
        faults.append("no merge settings")
    if f"repo:{name}" not in nodes:
        faults.append("not in architecture.toml")
    covered = updates.split("repositories:")[1].split()[0].split(",")
    if name not in covered:
        faults.append("not in the updates repositories")
    if f"{name} = {{" not in creation or not re.search(
        r"auto_init\s+= false", creation
    ):
        faults.append("not created empty by source-control/repositories.tf")
    if "prevent_destroy = true" not in creation:
        faults.append("its creation may be destroyed by a plan")
    return faults


def test_the_monorepo_is_declared_everywhere():
    assert not created_repository_faults(
        "cocreiamo",
        declared_merge_settings(),
        load_toml("architecture.toml")["nodes"],
        (ROOT.parent / ".github/workflows/updates.yml").read_text(),
        (ROOT / "source-control/repositories.tf").read_text(),
    )


def test_the_monorepo_is_declared_everywhere_detects_violation():
    assert (
        len(created_repository_faults("cocreiamo", {}, {}, "repositories: a,b", ""))
        == 5
    )


def test_edge_audit_log_is_read_daily_through_the_api():
    import edge_log

    workflow = (ROOT.parent / ".github/workflows/audit-log.yml").read_text()
    assert "schedule:" in workflow
    assert "environment: audit-archive" in workflow
    assert "environment: plan" not in workflow
    assert "mise run audit:fetch-edge-log" in workflow
    assert "retention-days: 7" in workflow
    task = (ROOT / "mise-tasks/audit/fetch-edge-log").read_text()
    assert "credentials plan" in task
    assert "seal edge-audit" in task
    archive = (ROOT / "bootstrap/audit-log.tf").read_text()
    bucket = re.search(
        r'resource "google_storage_bucket" "audit_archive" \{.*?name\s*=\s*"([^"]+)"',
        archive,
        re.DOTALL,
    )
    assert bucket and f"gs://{bucket.group(1)}/edge/" in task
    assert "--no-clobber" in task and "objectCreator" in archive
    assert (
        "gcloud storage cp"
        not in (ROOT.parent / ".github/workflows/audit-log.yml").read_text()
    )
    entries = [{"action": {"type": "create"}, "actor": {"email": "x"}}] * 2 + [
        {"action": {"type": "delete"}}
    ]
    assert edge_log.entries_of({"success": True, "result": entries}) == entries
    assert edge_log.summary(entries) == {"create": 2, "delete": 1}
    assert "x" not in "".join(edge_log.summary(entries))


def test_edge_audit_log_is_read_daily_through_the_api_detects_violation():
    import edge_log
    import pytest

    with pytest.raises(ValueError):
        edge_log.entries_of({"success": False, "result": []})
    with pytest.raises(TypeError):
        edge_log.entries_of({"success": True, "result": "not a list"})
    assert edge_log.summary([None, {"action": None}]) == {"unknown": 2}
    task = (ROOT / "mise-tasks/audit/fetch-edge-log").read_text()
    assert task.index("seal edge-audit") < task.index("gcloud storage cp")
    assert 'edge-audit.log"' not in task.split("gcloud storage cp")[1], (
        "only the encrypted file leaves"
    )


def test_edge_audit_log_is_read_daily_through_the_api_reads_every_page(
    monkeypatch, tmp_path, capsys
):
    import edge_log

    full = [{"action": {"type": "create"}}] * edge_log.PER_PAGE
    calls = []

    def fake(token, path):
        calls.append(path)
        if path == "/accounts":
            return {"success": True, "result": [{"id": "a"}]}
        page = int(path.rsplit("page=", 1)[1])
        last = [{"action": {"type": "delete"}}]
        return {"success": True, "result": full if page == 1 else last}

    monkeypatch.setattr(edge_log, "call", fake)
    monkeypatch.setenv("CLOUDFLARE_API_TOKEN", "t")
    target = tmp_path / "log"
    monkeypatch.setattr(sys, "argv", ["edge_log.py", str(target)])
    assert edge_log.main() == 0
    assert len(target.read_text().splitlines()) == edge_log.PER_PAGE + 1
    assert "delete: 1" in capsys.readouterr().out
    assert len(calls) == 3


def test_edge_audit_log_is_read_daily_through_the_api_reads_every_page_detects_violation(
    monkeypatch, tmp_path
):
    import edge_log

    target = tmp_path / "log"
    monkeypatch.setattr(sys, "argv", ["edge_log.py", str(target)])
    monkeypatch.delenv("CLOUDFLARE_API_TOKEN", raising=False)
    assert edge_log.main() == 1
    monkeypatch.setenv("CLOUDFLARE_API_TOKEN", "t")
    monkeypatch.setattr(
        edge_log, "call", lambda token, path: {"success": False, "result": None}
    )
    assert edge_log.main() == 1
    assert not target.exists()
    monkeypatch.setattr(edge_log, "MAX_PAGES", 1)
    monkeypatch.setattr(edge_log, "PER_PAGE", 1)
    monkeypatch.setattr(
        edge_log,
        "call",
        lambda token, path: {"success": True, "result": [{"id": "a"}]},
    )
    assert edge_log.main() == 1
