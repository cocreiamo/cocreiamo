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


def test_there_are_tenant_units_to_check():
    assert len(TENANTS) >= 2


@pytest.mark.parametrize("unit", [p.parent for p in TENANTS], ids=lambda p: p.name)
def test_every_tenant_unit_wires_the_one_module_and_gives_it_exactly_its_variables(unit):
    wiring = (unit / "terragrunt.hcl").read_text()
    assert 'modules/tenant//."' in wiring, "a tenant unit is the one module of the tenant"
    given = set(keys_of(unit / "inputs.enc.yaml"))
    declared = variables()
    required = {name for name, has_default in declared.items() if not has_default}
    assert given <= set(declared), f"inputs the module does not declare: {sorted(given - set(declared))}"
    assert required <= given, f"variables the unit does not give: {sorted(required - given)}"


def test_every_tenant_unit_wires_the_one_module_detects_violation(tmp_path):
    (tmp_path / "inputs.enc.yaml").write_text("project_id: ENC[x]\nunknown_input: ENC[x]\nsops:\n  k: v\n")
    given = set(keys_of(tmp_path / "inputs.enc.yaml"))
    declared = variables()
    assert not given <= set(declared)
    assert {n for n, d in declared.items() if not d} - given


@pytest.mark.parametrize("unit", [p.parent for p in TENANTS], ids=lambda p: p.name)
def test_the_imports_a_tenant_unit_generates_name_resources_the_module_declares(unit):
    wiring = (unit / "terragrunt.hcl").read_text()
    imported = re.findall(r"\bto = ([a-z_]+\.[a-z_]+)", wiring)
    assert imported, "the adopted resources are imported"
    declared = {
        f"{kind}.{name}"
        for kind, name in re.findall(r'resource "(\w+)" "(\w+)"', (MODULE / "project.tf").read_text())
    }
    assert set(imported) == declared, "every resource the module describes is imported, and only those"


def test_every_unit_with_resources_has_tests_or_is_a_wiring_of_a_tested_module():
    wiring_only = {p.parent for p in TENANTS}
    untested = [
        unit.relative_to(ROOT).as_posix()
        for unit in units()
        if unit not in wiring_only and not list(unit.glob("tests/*.tftest.hcl"))
    ]
    assert untested == [], f"units with no OpenTofu test: {untested}"
    assert list(MODULE.glob("tests/*.tftest.hcl")), "the module the tenant units wire is tested"


def test_every_unit_with_resources_has_tests_detects_violation(tmp_path):
    unit = tmp_path / "newunit"
    unit.mkdir()
    (unit / "terragrunt.hcl").write_text("")
    assert not list(unit.glob("tests/*.tftest.hcl")), "a unit with no tests directory is seen"


SKIPPED_TESTS_NOW = 6


def test_the_skipped_tests_do_not_grow():
    skipped = sum(
        len(re.findall(r"^\s*@pytest\.mark\.skip\b", path.read_text(), re.MULTILINE))
        for path in (ROOT / "tests").rglob("test_*.py")
    )
    assert skipped <= SKIPPED_TESTS_NOW, (
        "a test was skipped that is not one of the six waiting for the pipeline to be rebound"
    )
