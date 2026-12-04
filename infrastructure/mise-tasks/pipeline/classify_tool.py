"""What decides whether the pipeline approves an apply by itself (ADR-0021).

  classify_tool.py classify --json-dir DIR --units FILE [--doors FILE] [--changed-from REF]
                            [--apps-differ] [--merge-differ] [--summary FILE]
  classify_tool.py gate --repository OWNER/NAME --sha SHA [--doors FILE]

`classify` reads the plans of the units, as data (`tofu show -json`), and says whether the
apply may go on without the maintainer: only when no plan has a destroy, a replace, a forget, an import
or a resource that is a door (doors.toml), and nothing the apply runs from was changed by the
commit. `gate` adds the verdict of the reviewer and the switch of doors.toml, and writes
`auto=true|false` to $GITHUB_OUTPUT.

Both fail closed: what cannot be read, counted or recognised is a door. What is printed is
addresses, resource types and the name of a reason; no value of a plan is read into the output.
Standard library only. The decisions are functions of the data they are given.
"""

import argparse
import fnmatch
import json
import os
import subprocess
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOORS = ROOT / "doors.toml"
# The folder of the monorepo this tool belongs to: git names the files of a commit from the
# root of the repository.
REPOSITORY_FOLDER = ROOT.name

SAFE_ACTIONS = {"no-op", "create", "update", "read"}


# ---- The list ---------------------------------------------------------------------


def load_doors(path=DOORS):
    return tomllib.loads(Path(path).read_text())


def type_class(resource_type, doors):
    """'reversible', 'door' or 'unknown' for a resource type."""
    if resource_type in doors.get("reversible", []):
        return "reversible"
    if resource_type in doors.get("doors", {}):
        return "door"
    return "unknown"


def path_matches(path, pattern):
    if pattern.endswith("/**"):
        return path.startswith(pattern[:-2])
    return fnmatch.fnmatchcase(path, pattern)


# ---- The plans --------------------------------------------------------------------


def kinds_of(change):
    """The reasons, among destroy, replace, forget, import, move, unknown-action, why a change of
    a resource is not one the pipeline approves; none for a create or an update."""
    actions = change.get("change", {}).get("actions")
    if not isinstance(actions, list) or not actions:
        return ["unreadable"]
    kinds = []
    if "forget" in actions:
        # A removed block that destroys nothing: the state lets an object go and the
        # platform keeps it (a cell took it over). It is never approved by the pipeline.
        kinds.append("forget")
    if "delete" in actions:
        kinds.append("replace" if "create" in actions else "destroy")
    elif not set(actions) <= SAFE_ACTIONS | {"forget"}:
        kinds.append("unknown-action")
    if change.get("change", {}).get("importing") is not None:
        kinds.append("import")
    if change.get("previous_address") is not None:
        kinds.append("move")
    return kinds


def plan_findings(unit, plan, doors):
    """[(unit, address, reason)] of one plan: why it is not approved by the pipeline."""
    if (
        not isinstance(plan, dict)
        or "format_version" not in plan
        or plan.get("errored")
        or not isinstance(plan.get("resource_changes", []), list)
    ):
        return [(unit, "-", "unreadable")]
    found = []
    in_door_unit = any(path_matches(unit, pattern) for pattern in doors["door_units"])
    for change in plan.get("resource_changes", []):
        address = change.get("address")
        kinds = kinds_of(change)
        changed = change.get("change", {}).get("actions") != ["no-op"]
        if not isinstance(address, str) or not isinstance(change.get("type"), str):
            found.append((unit, str(address), "unreadable"))
            continue
        for kind in kinds:
            found.append((unit, address, kind))
        if not changed and not kinds:
            continue
        if "unreadable" in kinds:
            continue
        # A change whose actions are only a read is no change.
        if set(change["change"]["actions"]) <= {"no-op", "read"} and not kinds:
            continue
        if in_door_unit:
            found.append((unit, address, "door (unit)"))
        elif any(fnmatch.fnmatchcase(address, p) for p in doors["door_addresses"]):
            found.append((unit, address, "door (address)"))
        else:
            what = type_class(change["type"], doors)
            if what == "door":
                found.append((unit, address, f"door ({change['type']})"))
            elif what == "unknown":
                found.append((unit, address, f"unknown type ({change['type']})"))
    return found


def control_findings(changed, doors):
    """[(unit, address, reason)] for the files the commit changed that the apply runs from;
    `changed` is None when what the commit touches could not be read. The files are named
    from the root of the repository, which this folder is a part of: the paths of
    [control] are read from this folder (a file outside it never matches them), the paths
    of [control_root] from the root."""
    if changed is None:
        return [("-", "-", "the files of the commit could not be read")]
    patterns = doors["control"]["paths"]
    root_patterns = doors["control"].get("root_paths", [])
    folder = REPOSITORY_FOLDER + "/"

    def controlled(path):
        if any(path_matches(path, pattern) for pattern in root_patterns):
            return True
        # A path outside this folder is read as it is: it fails closed on a name that
        # looks like one of the folder's, and a file of another folder never matches.
        inside = path.removeprefix(folder) if path.startswith(folder) else path
        return any(path_matches(inside, pattern) for pattern in patterns)

    return [("-", path, "control file") for path in sorted(changed) if controlled(path)]


def classify(plans, units, doors, changed, apps_differ=False, merge_differ=False):
    """(clear, findings). `plans` is {unit: plan or None}; `units` the units whose plan is
    not empty: each one needs its plan, and a plan nobody listed is read as well."""
    findings = []
    for unit in sorted(set(units) | set(plans)):
        if unit not in plans or plans[unit] is None:
            findings.append((unit, "-", "unreadable"))
        else:
            findings += plan_findings(unit, plans[unit], doors)
    if apps_differ:
        findings.append(("-", "apps", "the Apps differ from their files"))
    if merge_differ:
        findings.append(("-", "merge settings", "the merge settings differ"))
    findings += control_findings(changed, doors)
    return not findings, findings


def render(clear, findings):
    lines = ["### Approval", ""]
    if clear:
        lines.append(
            "No destroy, replace, import or one-way door: the pipeline may approve this apply "
            "itself, once the reviewer's verdict is positive."
        )
    else:
        lines.append("The maintainer approves this apply. Why:")
        lines.append("")
        for unit, address, reason in findings:
            lines.append(f"- `{unit}` `{address}`: {reason}")
    return "\n".join(lines) + "\n"


# ---- The files --------------------------------------------------------------------


def read_plans(json_dir):
    """{unit: plan or None} of the `tfplan.json` files under json_dir. A plan made with
    --affected is under `@HEAD/`."""
    plans = {}
    base = Path(json_dir)
    for file in sorted(base.rglob("tfplan.json")):
        unit = file.parent.relative_to(base).as_posix().removeprefix("@HEAD/")
        try:
            plans[unit] = json.loads(file.read_text())
        except OSError, ValueError:
            plans[unit] = None
    return plans


def read_units(path):
    try:
        return [u for u in Path(path).read_text().split() if u]
    except OSError:
        return None


def changed_files(ref):
    """The files the commit changes, compared with `ref`; None when git cannot say."""
    try:
        out = subprocess.run(
            ["git", "diff", "--name-only", "-z", ref, "HEAD"],
            cwd=ROOT,
            check=True,
            capture_output=True,
            text=True,
        ).stdout
    except OSError, subprocess.CalledProcessError:
        return None
    return [name for name in out.split("\0") if name]


def write_output(name, value):
    target = os.environ.get("GITHUB_OUTPUT")
    if target:
        with open(target, "a") as handle:
            handle.write(f"{name}={value}\n")


def run_classify(args):
    try:
        doors = load_doors(args.doors)
        units = read_units(args.units)
        plans = read_plans(args.json_dir)
        changed = changed_files(args.changed_from) if args.changed_from else None
    except (OSError, ValueError, KeyError) as error:
        print(f"approval: the list could not be read ({type(error).__name__})")
        write_output("clear", "false")
        return 0
    if units is None:
        clear, findings = False, [("-", "-", "the list of units could not be read")]
    else:
        clear, findings = classify(
            plans, units, doors, changed, args.apps_differ, args.merge_differ
        )
    text = render(clear, findings)
    print(text)
    if args.summary:
        with open(args.summary, "a") as handle:
            handle.write("\n" + text)
    write_output("clear", "true" if clear else "false")
    return 0


# ---- The verdict ------------------------------------------------------------------


def verdict_faults(sha, pull, commit_authors, status, doors):
    """Why the verdict of the reviewer does not allow the pipeline to approve; [] when it does.
    `pull` is the pull request that produced the commit `sha`, `commit_authors` the logins of
    the authors and committers of its commits, `status` the combined status of its head."""
    rule = doors["verdict"]
    reviewer = f"{rule['reviewer_app']}[bot]"
    if not isinstance(pull, dict) or not pull.get("merged"):
        return ["the commit does not come from a merged pull request"]
    if pull.get("merge_commit_sha") != sha:
        return ["the pull request did not produce this commit"]
    if (pull.get("base") or {}).get("ref") != "main":
        return ["the pull request was not merged into main"]
    verdicts = [
        s
        for s in (status or {}).get("statuses", [])
        if s.get("context") == rule["context"]
    ]
    if not verdicts:
        return ["the reviewer wrote no verdict"]
    verdict = verdicts[0]
    if verdict.get("state") != "success":
        return [f"the verdict is {verdict.get('state')}"]
    writer = (verdict.get("creator") or {}).get("login")
    if writer != reviewer:
        return ["the verdict was not written by the reviewer App"]
    authors = {a for a in commit_authors if a} | {(pull.get("user") or {}).get("login")}
    if writer in authors:
        return ["the reviewer wrote the change it judged"]
    if (status or {}).get("sha") != (pull.get("head") or {}).get("sha"):
        return ["the verdict is not on the head of the pull request"]
    return []


def gh_json(*args):
    out = subprocess.run(
        ["gh", "api", *args], check=True, capture_output=True, text=True
    ).stdout
    return json.loads(out)


def read_pull(repository, sha):
    pulls = gh_json(f"repos/{repository}/commits/{sha}/pulls")
    if not isinstance(pulls, list) or len(pulls) != 1:
        return None, [], None
    number = pulls[0]["number"]
    pull = gh_json(f"repos/{repository}/pulls/{number}")
    commits = gh_json(
        "--paginate", "--slurp", f"repos/{repository}/pulls/{number}/commits"
    )
    authors = []
    for page in commits:
        for commit in page:
            for who in ("author", "committer"):
                authors.append((commit.get(who) or {}).get("login"))
    status = gh_json(f"repos/{repository}/commits/{pull['head']['sha']}/status")
    return pull, authors, status


def decide(clear, enabled, faults):
    """(auto, why): the pipeline approves only when the switch is on, the plan is clear and
    the verdict holds."""
    if not enabled:
        return False, "automatic approval is switched off"
    if not clear:
        return (
            False,
            "the plan has a destroy, a replace, an import, a door or a control file",
        )
    if faults:
        return False, "; ".join(faults)
    return True, "no destroy, no door, and the reviewer's verdict holds"


def run_gate(args):
    clear = os.environ.get("PLAN_CLEAR") == "true"
    enabled = False
    try:
        doors = load_doors(args.doors)
        enabled = doors.get("approval", {}).get("enabled") is True
        if enabled and clear:
            pull, authors, status = read_pull(args.repository, args.sha)
            faults = verdict_faults(args.sha, pull, authors, status, doors)
        else:
            faults = []
    except (
        OSError,
        ValueError,
        KeyError,
        TypeError,
        IndexError,
        subprocess.SubprocessError,
    ) as error:  # fail closed
        faults = [f"the verdict could not be read ({type(error).__name__})"]
    auto, why = decide(clear, enabled, faults)
    print(f"approval: {'by the pipeline' if auto else 'by the maintainer'}: {why}")
    write_output("auto", "true" if auto else "false")
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = parser.add_subparsers(dest="command", required=True)
    one = sub.add_parser("classify")
    one.add_argument("--json-dir", required=True)
    one.add_argument("--units", required=True)
    one.add_argument("--doors", default=str(DOORS))
    one.add_argument("--changed-from")
    one.add_argument("--apps-differ", action="store_true")
    one.add_argument("--merge-differ", action="store_true")
    one.add_argument("--summary")
    two = sub.add_parser("gate")
    two.add_argument("--repository", required=True)
    two.add_argument("--sha", required=True)
    two.add_argument("--doors", default=str(DOORS))
    args = parser.parse_args(argv)
    return run_classify(args) if args.command == "classify" else run_gate(args)


if __name__ == "__main__":
    sys.exit(main())
