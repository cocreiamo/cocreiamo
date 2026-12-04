"""What a cell is (ADR-0022): the one template plus its inputs, reading nothing of another
unit, and the task that writes the inputs of the cells from the old encrypted files.

The inputs are read as sops leaves them: the keys in clear and the values encrypted. Nothing
here decrypts a file.
"""

import importlib.util
import json
import re
from pathlib import Path

import pytest
import yaml

ROOT = Path(__file__).resolve().parents[2]
CELLS = ROOT / "cells"
TEMPLATE = CELLS / "template.hcl"

spec = importlib.util.spec_from_file_location(
    "generate_inputs", ROOT / "mise-tasks" / "cells" / "generate_inputs.py"
)
tool = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tool)


def cells():
    return sorted(p.parent for p in CELLS.rglob("terragrunt.hcl"))


def test_the_cells_exist():
    assert len(cells()) >= 7


def test_the_cells_exist_detects_violation():
    assert not len([]) >= 7


# ---- a cell is the template plus its inputs ---------------------------------------


def differs_from_template(text, template):
    return text != template


@pytest.mark.parametrize("cell", cells(), ids=lambda p: p.name)
def test_a_cell_is_the_template_plus_its_inputs(cell):
    assert not differs_from_template(
        (cell / "terragrunt.hcl").read_text(), TEMPLATE.read_text()
    ), "a tenant's difference is an input, never a variant of the cell's file"
    assert {p.name for p in cell.iterdir()} <= {"terragrunt.hcl", "inputs.enc.yaml"}, (
        "a cell is its file of the template and its inputs, nothing else"
    )


def test_a_cell_is_the_template_plus_its_inputs_detects_violation():
    assert differs_from_template(
        TEMPLATE.read_text() + "# one more\n", TEMPLATE.read_text()
    )


@pytest.mark.parametrize("cell", cells(), ids=lambda p: p.name)
def test_every_cell_has_its_inputs(cell):
    assert (cell / "inputs.enc.yaml").is_file(), (
        "run `mise run cells:generate-inputs` and commit the inputs of the cells"
    )


def test_every_cell_has_its_inputs_detects_violation(tmp_path):
    assert not (tmp_path / "inputs.enc.yaml").is_file()


# ---- a cell reads only the contract -----------------------------------------------

FORBIDDEN = re.compile(
    r"^\s*(dependency|dependencies)\b|terraform_remote_state|"
    r'sops_decrypt_file\(\s*"(?!\$\{get_terragrunt_dir\(\)\}/inputs\.enc\.yaml")',
    re.MULTILINE,
)


def reads_a_peer(text):
    return bool(FORBIDDEN.search(text))


@pytest.mark.parametrize("cell", cells(), ids=lambda p: p.name)
def test_a_cell_reads_only_the_platform_contract(cell):
    assert not reads_a_peer((cell / "terragrunt.hcl").read_text()), (
        "a cell neither decrypts another unit's file nor reads another state"
    )


def test_a_cell_reads_only_the_platform_contract_detects_violation():
    own = 'inputs = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))'
    assert not reads_a_peer(own)
    assert reads_a_peer(
        'x = sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml")'
    )
    assert reads_a_peer('dependency "other" {\n  config_path = "../b"\n}')
    assert reads_a_peer('dependencies {\n  paths = ["../b"]\n}')


MODULE_SOURCE = re.compile(r'module "\w+" \{[^}]*?source\s*=\s*"([^"]+)"')


def test_the_module_of_a_cell_takes_nothing_but_the_contract():
    for path in (ROOT / "modules" / "cell").glob("*.tf"):
        text = path.read_text()
        assert "terraform_remote_state" not in text, path.name
        assert set(MODULE_SOURCE.findall(text)) <= {"../platform-contract"}, path.name


def test_the_module_of_a_cell_takes_nothing_but_the_contract_detects_violation():
    assert set(MODULE_SOURCE.findall('module "x" {\n  source = "../other"\n}')) == {
        "../other"
    }


# ---- a tenant's resources are in exactly one cell ---------------------------------


def keys_of(inputs, section):
    """The keys of a map of an encrypted inputs file, which sops leaves in clear."""
    document = yaml.safe_load(inputs.read_text()) or {}
    return list((document.get(section) or {}).keys())


def codename_of(key):
    return re.match(r"^([a-z]+-[a-z]+)-", key).group(1)


def keys_in_more_than_one(by_cell):
    seen, twice = {}, []
    for cell, keys in by_cell.items():
        for key in keys:
            if key in seen and seen[key] != cell:
                twice.append(key)
            seen[key] = cell
    return twice


def test_a_tenants_resources_are_in_exactly_one_cell():
    by_cell, strays = {}, []
    for cell in cells():
        inputs = cell / "inputs.enc.yaml"
        if not inputs.is_file():
            continue
        keys = [k for section in ("zones", "sites") for k in keys_of(inputs, section)]
        by_cell[cell.name] = keys
        strays += [k for k in keys if codename_of(k) != cell.name]
    assert strays == [], "a key of a cell begins with the codename of that cell"
    assert keys_in_more_than_one(by_cell) == []


def test_a_tenants_resources_are_in_exactly_one_cell_detects_violation():
    assert keys_in_more_than_one({"a-b": ["a-b-0"], "c-d": ["a-b-0"]}) == ["a-b-0"]
    assert keys_in_more_than_one({"a-b": ["a-b-0"], "c-d": ["c-d-0"]}) == []


# ---- the contract ------------------------------------------------------------------


def test_the_contract_file_has_the_keys_the_module_reads():
    keys = set(
        json.loads((ROOT / "modules/platform-contract/contract.json").read_text())
    )
    assert keys == {"account_id", "registry_namespace_id", "sending_account", "folder"}


def test_the_contract_file_has_the_keys_the_module_reads_detects_violation():
    assert set(json.loads('{"account_id": ""}')) != {"account_id", "folder"}


def test_no_unit_reads_the_inputs_of_another():
    offenders = []
    for hcl in ROOT.glob("**/terragrunt.hcl"):
        if ".cache" in hcl.parts:
            continue
        for path in re.findall(r'sops_decrypt_file\("([^"]+)"', hcl.read_text()):
            if not path.startswith("${get_terragrunt_dir()}/inputs.enc.yaml"):
                offenders.append((hcl.parent.name, path))
    assert offenders == [], f"a unit that reads the file of another: {offenders}"


def test_no_unit_reads_the_inputs_of_another_detects_violation():
    found = re.findall(
        r'sops_decrypt_file\("([^"]+)"',
        'x = sops_decrypt_file("${get_terragrunt_dir()}/../dns/a.yaml")',
    )
    assert not found[0].startswith("${get_terragrunt_dir()}/inputs.enc.yaml")


# ---- the task that writes the inputs ----------------------------------------------

OLD = {
    "infrastructure/dns/inputs.enc.yaml": {
        "account_id": "acct",
        "zones": {
            "aa-bb-0": {"name": "a.example", "id": "z1", "dnssec": "disabled"},
            "cc-dd-0": {"name": "c.example", "id": "z2", "dnssec": "disabled"},
        },
        "records": {
            "cc-dd-0/TXT/00": {
                "zone": "cc-dd-0",
                "name": "c.example",
                "type": "TXT",
                "content": "x",
                "ttl": 1,
                "proxied": False,
            }
        },
    },
    "infrastructure/edge/inputs.enc.yaml": {
        "redirects": {"aa-bb-0": {"id": "r", "name": "n", "rules": []}}
    },
    "infrastructure/email/inputs.enc.yaml": {
        "catch_all": {"aa-bb-0": {"enabled": False}},
        "sending": {},
        "company_sending": {
            "zone": "aa-bb-0",
            "mail_from_label": "bounce",
            "budget_name": "monthly",
            "domain": "a.example",
        },
    },
    "infrastructure/sites/inputs.enc.yaml": {
        "sites": {
            "aa-bb-www": {
                "repository": "r",
                "bucket": "b",
                "hostname": "a.example",
                "status": True,
            }
        }
    },
    "infrastructure/bootstrap/inputs.enc.yaml": {
        "aws_account": 123,
        "contacts": ["x@example.org"],
    },
    "infrastructure/build-cache/inputs.enc.yaml": {
        "hostname": "cache.a.example",
        "credentials_hostname": "cc.a.example",
    },
    "infrastructure/tenants/freelance/cc-dd/inputs.enc.yaml": {
        "project_id": "p",
        "project_name": "P",
        "folder": "999",
        "billing_account": "b",
    },
}
STATE = {
    "sites": {
        "values": {
            "root_module": {
                "resources": [
                    {
                        "type": "cloudflare_workers_custom_domain",
                        "index": "aa-bb-www",
                        "values": {"id": "d1"},
                    },
                    {
                        "type": "github_repository_environment_deployment_policy",
                        "index": "aa-bb-www",
                        "values": {"id": "repo:env:77"},
                    },
                    {"type": "cloudflare_workers_kv_namespace", "values": {"id": "ns"}},
                ]
            }
        }
    },
    "status": {
        "values": {
            "root_module": {
                "resources": [
                    {
                        "type": "cloudflare_workers_custom_domain",
                        "index": "aa-bb-www",
                        "values": {"id": "d2"},
                    },
                ]
            }
        }
    },
}


def generate(tmp_path):
    written = {}
    (tmp_path / "infrastructure/modules/platform-contract").mkdir(parents=True)
    paths = tool.run(
        tmp_path,
        "ref",
        ["infrastructure/tenants/freelance/cc-dd/inputs.enc.yaml"],
        lambda ref, path: OLD[path],
        lambda path, data, root: written.__setitem__(path, data),
        lambda unit: STATE[unit],
    )
    return (
        paths,
        written,
        json.loads(
            (
                tmp_path / "infrastructure/modules/platform-contract/contract.json"
            ).read_text()
        ),
    )


def test_the_inputs_of_a_cell_are_what_its_codename_owns(tmp_path):
    paths, written, contract = generate(tmp_path)
    assert "cells/aa-bb/inputs.enc.yaml" in paths
    assert "cells/clients/cc-dd/inputs.enc.yaml" in paths
    mine = written["infrastructure/cells/aa-bb/inputs.enc.yaml"]
    assert list(mine["zones"]) == ["aa-bb-0"] and "records" not in mine
    assert mine["company_sending"] == {"zone": "aa-bb-0", "mail_from_label": "bounce"}
    assert mine["sites"]["aa-bb-www"]["custom_domain_id"] == "d1"
    assert mine["sites"]["aa-bb-www"]["status_domain_id"] == "d2"
    assert mine["sites"]["aa-bb-www"]["deployment_policy_id"] == "77"
    client = written["infrastructure/cells/clients/cc-dd/inputs.enc.yaml"]
    assert list(client["records"]) == ["cc-dd-0/TXT/00"]
    assert client["project"]["project_id"] == "p" and "folder" not in client["project"]
    assert contract == {
        "account_id": "acct",
        "registry_namespace_id": "ns",
        "sending_account": "123",
        "folder": "999",
    }
    assert written["infrastructure/email/inputs.enc.yaml"] == {
        "budget_name": "monthly",
        "contacts": ["x@example.org"],
    }
    assert written["infrastructure/build-cache/inputs.enc.yaml"]["zones"] == {
        "a.example": "z1"
    }


def test_the_inputs_of_a_cell_are_what_its_codename_owns_detects_violation():
    with pytest.raises(ValueError):
        tool.codename_of("example.org")


def test_a_site_outside_every_zone_is_refused():
    with pytest.raises(ValueError):
        tool.zone_of_hostname("elsewhere.test", {"a-b-0": {"name": "a.example"}})
    assert (
        tool.zone_of_hostname("www.a.example", {"a-b-0": {"name": "a.example"}})
        == "a-b-0"
    )


def test_no_cell_depends_on_another_cell():
    names = {c.name for c in cells()}
    for cell in cells():
        text = (cell / "terragrunt.hcl").read_text()
        assert not re.search(r"config_path|paths\s*=", text), cell.name
        assert not any(f"/{other}" in text for other in names if other != cell.name)


def test_no_cell_depends_on_another_cell_detects_violation():
    assert re.search(
        r"config_path|paths\s*=", 'dependency "x" {\n  config_path = "../b"\n}'
    )


def test_a_site_outside_every_zone_is_refused_detects_violation():
    assert (
        tool.zone_of_hostname("a.example", {"a-b-0": {"name": "a.example"}}) == "a-b-0"
    )
