"""The trial of the migration to cells (ADR-0022), on a throwaway tree of units made of
`terraform_data` and a local state: no provider, no credential, nothing reaches a platform.

It answers what the design assumed and could not read: which units a change selects, which
action a `removed` block has in a plan, and whether a failed cell stops the others. What it
cannot answer is anything about a real provider; that is tried on the first cell the pipeline
applies, which the founder approves.
"""

import json
import subprocess
from pathlib import Path

ROOT_HCL = (
    'generate "backend" {\n  path      = "backend.tf"\n  if_exists = "overwrite"\n'
    '  contents  = "terraform {\\n  backend \\"local\\" {\\n    path = \\"${get_parent_terragrunt_dir()}'
    '/state/${path_relative_to_include()}.tfstate\\"\\n  }\\n}\\n"\n}\n'
)
UNIT = 'include "root" {\n  path = find_in_parent_folders("root.hcl")\n}\n'
CELL = UNIT + 'terraform {\n  source = "${get_parent_terragrunt_dir()}/modules//m"\n}\n'
RESOURCE = 'resource "terraform_data" "x" {\n  input = "%s"\n}\n'
FORGET = (
    "removed {\n  from = terraform_data.x\n  lifecycle {\n    destroy = false\n  }\n}\n"
)
FAILING = (
    'resource "terraform_data" "z" {\n  input = "v"\n  lifecycle {\n    precondition {\n'
    '      condition     = false\n      error_message = "refused"\n    }\n  }\n}\n'
)


def run(command, cwd, check=True):
    return subprocess.run(command, cwd=cwd, check=check, capture_output=True, text=True)


def commit(tree, message):
    run(["git", "add", "-A"], tree)
    run(
        [
            "git",
            "-c",
            "user.email=t@example.org",
            "-c",
            "user.name=t",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qm",
            message,
        ],
        tree,
    )


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def throwaway(tmp_path):
    tree = tmp_path / "tree"
    write(tree / "root.hcl", ROOT_HCL)
    write(tree / "modules/m/main.tf", RESOURCE % "m1")
    for cell in ("a", "b", "c"):
        write(tree / f"cells/{cell}/terragrunt.hcl", CELL)
    run(["git", "init", "-q", "."], tree)
    commit(tree, "one")
    return tree


def selected(tree):
    out = run(["terragrunt", "find", "--filter", "[HEAD~1...HEAD]"], tree).stdout
    return sorted(line.strip() for line in out.splitlines() if line.strip())


def test_a_change_to_one_tenant_plans_only_its_cell(tmp_path):
    tree = throwaway(tmp_path)
    write(tree / "cells/b/inputs.yaml", "changed: true\n")
    commit(tree, "two")
    assert selected(tree) == ["cells/b"], (
        "the inputs of one cell select that cell alone"
    )


def test_a_change_to_the_template_plans_every_cell(tmp_path):
    tree = throwaway(tmp_path)
    write(tree / "modules/m/main.tf", RESOURCE % "m2")
    commit(tree, "two")
    assert selected(tree) == ["cells/a", "cells/b", "cells/c"], (
        "a change of the module of the cells is a change of every cell, and each is planned"
    )


def test_a_change_to_one_tenant_plans_only_its_cell_detects_violation(tmp_path):
    tree = throwaway(tmp_path)
    write(tree / "modules/m/main.tf", RESOURCE % "m2")
    commit(tree, "two")
    assert selected(tree) != ["cells/b"]


def old_units(tmp_path):
    tree = tmp_path / "old"
    write(tree / "root.hcl", ROOT_HCL)
    for unit in ("e", "f"):
        write(tree / f"old/{unit}/terragrunt.hcl", UNIT)
        write(tree / f"old/{unit}/main.tf", RESOURCE % "v")
    run(
        [
            "terragrunt",
            "run",
            "--all",
            "--non-interactive",
            "--",
            "apply",
            "-auto-approve",
            "-input=false",
        ],
        tree,
    )
    return tree


def plan_all(tree):
    return run(
        [
            "terragrunt",
            "run",
            "--all",
            "--non-interactive",
            "--out-dir",
            str(tree / "plans"),
            "--json-out-dir",
            str(tree / "json"),
            "--",
            "plan",
            "-input=false",
            "-lock=false",
        ],
        tree,
        check=False,
    )


def actions(tree, unit):
    plan = json.loads((tree / f"json/old/{unit}/tfplan.json").read_text())
    return [change["change"]["actions"] for change in plan["resource_changes"]]


def test_a_migration_step_destroys_nothing(tmp_path):
    tree = old_units(tmp_path)
    for unit in ("e", "f"):
        write(tree / f"old/{unit}/main.tf", FORGET)
    plan_all(tree)
    assert actions(tree, "e") == [["forget"]], (
        "a removed block that does not destroy is a forget, and nothing is deleted"
    )


def test_a_migration_step_destroys_nothing_detects_violation(tmp_path):
    tree = old_units(tmp_path)
    write(
        tree / "old/e/main.tf",
        "removed {\n  from = terraform_data.x\n  lifecycle {\n    destroy = true\n  }\n}\n",
    )
    write(tree / "old/f/main.tf", FORGET)
    plan_all(tree)
    assert actions(tree, "e") == [["delete"]], (
        "a removed block that says destroy is the one that deletes"
    )


def test_a_failed_cell_does_not_stop_the_others(tmp_path):
    tree = old_units(tmp_path)
    write(tree / "old/e/main.tf", FORGET)
    write(tree / "old/f/main.tf", FORGET)
    write(tree / "old/f/z.tf", FAILING)
    result = plan_all(tree)
    assert result.returncode != 0, "a failed unit fails the run"
    assert actions(tree, "e") == [["forget"]], "the unit that did not fail is planned"
    assert not (tree / "json/old/f/tfplan.json").exists()


def test_a_failed_cell_does_not_stop_the_others_detects_violation(tmp_path):
    tree = old_units(tmp_path)
    write(tree / "old/e/main.tf", FORGET)
    write(tree / "old/f/main.tf", FORGET)
    result = plan_all(tree)
    assert result.returncode == 0


def test_a_change_to_the_template_plans_every_cell_detects_violation(tmp_path):
    tree = throwaway(tmp_path)
    write(tree / "cells/c/inputs.yaml", "changed: true\n")
    commit(tree, "two")
    assert selected(tree) != ["cells/a", "cells/b", "cells/c"]
