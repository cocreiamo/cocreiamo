"""The graph of the units is written: a unit that takes a value from another unit's file declares it.

The units read each other's encrypted inputs by a path (`../<unit>/...`); the files are never
decrypted here, only the text of terragrunt.hcl is read.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
READ = re.compile(r'"\$\{get_terragrunt_dir\(\)\}/\.\./([\w-]+)/')
DECLARED = re.compile(
    r'dependency\s+"[\w-]+"\s*\{[^}]*config_path\s*=\s*"\.\./([\w-]+)"', re.DOTALL
)


def undeclared(text):
    """The units whose file the text reads and for which it declares no dependency."""
    return sorted(set(READ.findall(text)) - set(DECLARED.findall(text)))


def test_a_unit_that_reads_another_units_file_declares_a_dependency():
    """Cells and platform units: a cell reads the contract and declares none (ADR-0022)."""
    units = sorted(
        p
        for pattern in (
            "*/terragrunt.hcl",
            "cells/*/terragrunt.hcl",
            "cells/clients/*/terragrunt.hcl",
        )
        for p in ROOT.glob(pattern)
    )
    assert len(units) >= 10
    faults = {
        str(p.parent.name): undeclared(p.read_text())
        for p in units
        if undeclared(p.read_text())
    }
    assert not faults, (
        f'{faults}: add `dependency "<unit>" {{ config_path = "../<unit>" }}`; '
        "`mise run dag:show` prints the graph"
    )


def test_a_unit_that_reads_another_units_file_declares_a_dependency_detects_violation():
    reads = 'x = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml"))'
    declared = 'dependency "dns" {\n  config_path = "../dns"\n}\n'
    assert undeclared(reads) == ["dns"]
    assert undeclared(reads + declared) == []
    assert undeclared(reads + 'dependencies {\n  paths = ["../dns"]\n}') == ["dns"]
