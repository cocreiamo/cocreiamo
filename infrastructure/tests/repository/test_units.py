"""The units as written: what the tests of a unit and the pipeline rely on, read from the files.

A unit without its own OpenTofu test is tested through the module it wires, so what it passes
to the module and what it imports must match that module.
"""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
CELLS = ROOT / "cells"


def units():
    return sorted(
        p.parent
        for p in ROOT.glob("**/terragrunt.hcl")
        if ".cache" not in p.parts and p.parent != ROOT
    )


def declares_anything(unit):
    """Whether a unit describes a resource or calls a module: a unit that only forgets what
    a cell holds now has nothing to test, and a cell is tested through its module."""
    return any(
        re.search(r'^(resource|module|data) "', path.read_text(), re.MULTILINE)
        for path in unit.glob("*.tf")
    )


def test_every_unit_with_resources_has_tests():
    cells = {p.parent for p in CELLS.rglob("terragrunt.hcl")}
    untested = [
        unit.relative_to(ROOT).as_posix()
        for unit in units()
        if unit not in cells
        and declares_anything(unit)
        and not list(unit.glob("tests/*.tftest.hcl"))
    ]
    assert untested == [], f"units with no OpenTofu test: {untested}"
    assert list((ROOT / "modules" / "cell").glob("tests/*.tftest.hcl")), (
        "the module the cells wire is tested"
    )


def test_every_unit_with_resources_has_tests_detects_violation(tmp_path):
    unit = tmp_path / "newunit"
    unit.mkdir()
    (unit / "terragrunt.hcl").write_text("")
    (unit / "main.tf").write_text('resource "a" "b" {}\n')
    assert declares_anything(unit)
    assert not list(unit.glob("tests/*.tftest.hcl")), (
        "a unit with no tests directory is seen"
    )
    (unit / "main.tf").write_text('removed {\n  from = a.b\n}\n')
    assert not declares_anything(unit), "a unit that only forgets declares nothing"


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
