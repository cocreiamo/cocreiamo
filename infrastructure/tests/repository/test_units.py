"""The units as written: what the tests of a unit and the pipeline rely on, read from the files.

A unit without its own OpenTofu test is tested through the module it wires, so what it passes
to the module and what it imports must match that module.
"""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
TENANTS = sorted((ROOT / "tenants").glob("*/*/terragrunt.hcl"))
MODULE = ROOT / "modules" / "tenant"


def units():
    return sorted(
        p.parent
        for p in ROOT.glob("**/terragrunt.hcl")
        if ".cache" not in p.parts and p.parent != ROOT
    )


def variables():
    text = (MODULE / "variables.tf").read_text()
    found = {}
    for name, body in re.findall(r'variable "(\w+)" \{(.*?)\n\}', text, re.DOTALL):
        found[name] = "default" in body
    return found


def keys_of(inputs):
    """The keys of a sops file: they are in clear, the values are not."""
    keys = []
    for line in inputs.read_text().splitlines():
        if line.startswith("sops:"):
            break
        found = re.match(r"([A-Za-z_]\w*):", line)
        if found:
            keys.append(found.group(1))
    return keys


def test_every_tenant_unit_wires_the_one_module_tenant_units_exist():
    assert len(TENANTS) >= 2


def test_every_tenant_unit_wires_the_one_module_tenant_units_exist_detects_violation():
    assert not len(TENANTS[:1]) >= 2, "one unit is too few to be a check of every one"


@pytest.mark.parametrize("unit", [p.parent for p in TENANTS], ids=lambda p: p.name)
def test_every_tenant_unit_wires_the_one_module(unit):
    wiring = (unit / "terragrunt.hcl").read_text()
    assert 'modules/tenant//."' in wiring, (
        "a tenant unit is the one module of the tenant"
    )
    given = set(keys_of(unit / "inputs.enc.yaml"))
    declared = variables()
    required = {name for name, has_default in declared.items() if not has_default}
    assert given <= set(declared), (
        f"inputs the module does not declare: {sorted(given - set(declared))}"
    )
    assert required <= given, (
        f"variables the unit does not give: {sorted(required - given)}"
    )


def test_every_tenant_unit_wires_the_one_module_detects_violation(tmp_path):
    (tmp_path / "inputs.enc.yaml").write_text(
        "project_id: ENC[x]\nunknown_input: ENC[x]\nsops:\n  k: v\n"
    )
    given = set(keys_of(tmp_path / "inputs.enc.yaml"))
    declared = variables()
    assert not given <= set(declared)
    assert {n for n, d in declared.items() if not d} - given


def imports_differ(wiring, project):
    imported = re.findall(r"\bto = ([a-z_]+\.[a-z_]+)", wiring)
    declared = {
        f"{kind}.{name}"
        for kind, name in re.findall(r'resource "(\w+)" "(\w+)"', project)
    }
    return not imported or set(imported) != declared


@pytest.mark.parametrize("unit", [p.parent for p in TENANTS], ids=lambda p: p.name)
def test_every_tenant_unit_wires_the_one_module_imports(unit):
    wiring = (unit / "terragrunt.hcl").read_text()
    project = (MODULE / "project.tf").read_text()
    assert not imports_differ(wiring, project), (
        "every resource the module describes is imported, and only those"
    )


def test_every_tenant_unit_wires_the_one_module_imports_detects_violation():
    project = 'resource "a_kind" "one" {}\n'
    assert not imports_differ("to = a_kind.one", project)
    assert imports_differ("to = a_kind.other", project)
    assert imports_differ("to = a_kind.one\nto = a_kind.two", project)
    assert imports_differ("", project)


def test_every_unit_with_resources_has_tests():
    wiring_only = {p.parent for p in TENANTS}
    untested = [
        unit.relative_to(ROOT).as_posix()
        for unit in units()
        if unit not in wiring_only and not list(unit.glob("tests/*.tftest.hcl"))
    ]
    assert untested == [], f"units with no OpenTofu test: {untested}"
    assert list(MODULE.glob("tests/*.tftest.hcl")), (
        "the module the tenant units wire is tested"
    )


def test_every_unit_with_resources_has_tests_detects_violation(tmp_path):
    unit = tmp_path / "newunit"
    unit.mkdir()
    (unit / "terragrunt.hcl").write_text("")
    assert not list(unit.glob("tests/*.tftest.hcl")), (
        "a unit with no tests directory is seen"
    )


SKIPPED_TESTS_NOW = 6


def skipped_tests(directory):
    return sum(
        len(re.findall(r"^\s*@pytest\.mark\.skip\b", path.read_text(), re.MULTILINE))
        for path in directory.rglob("test_*.py")
    )


def test_the_skipped_tests_do_not_grow():
    assert skipped_tests(ROOT / "tests") <= SKIPPED_TESTS_NOW, (
        "a test was skipped that is not one of the six waiting for the pipeline to be rebound"
    )


def test_the_skipped_tests_do_not_grow_detects_violation(tmp_path):
    (tmp_path / "test_x.py").write_text(
        "@pytest.mark.skip\ndef test_a(): pass\n" * (SKIPPED_TESTS_NOW + 1)
    )
    assert skipped_tests(tmp_path) > SKIPPED_TESTS_NOW
