"""The schemas of the configuration files that are not code (mise-tasks/schemas/schemas_check.py)."""

import json
import shutil
import tomllib
from pathlib import PurePosixPath

import schemas_check as sc
from sysml_model import ROOT

MONOREPO = ROOT.parent
ENTRIES = tomllib.loads((MONOREPO / sc.MAP).read_text())["schema"]


def test_every_configuration_file_that_is_not_code_matches_its_schema():
    from tree_files import repository_files

    files = repository_files(MONOREPO)
    assert PurePosixPath("services/status/wrangler.jsonc") in files
    assert sc.faults_of(files, ENTRIES) == []
    if shutil.which("check-jsonschema"):
        mapping, _ = sc.governed_by([str(f) for f in files], ENTRIES)
        assert sc.validate(MONOREPO, mapping) == []


def test_every_configuration_file_that_is_not_code_matches_its_schema_detects_violation(
    tmp_path,
):
    entries = [{"schema": "a.json", "files": ["services/*/wrangler.jsonc"]}]
    path = PurePosixPath
    assert sc.faults_of([path("services/x/wrangler.jsonc")], entries) == []
    assert sc.faults_of(
        [path("services/y/wrangler.jsonc"), path("services/z/wrangler.jsonc")],
        entries[:0],
    )
    assert sc.faults_of([path("infrastructure/new.yaml")], entries)
    both = entries + [{"schema": "a.json", "files": ["infrastructure/ok.yaml"]}]
    assert (
        sc.faults_of(
            [
                path("services/x/wrangler.jsonc"),
                path("infrastructure/ok.yaml"),
                path("infrastructure/s.enc.yaml"),
            ],
            both,
        )
        == []
    )
    assert sc.faults_of([], entries), "a pattern that matches nothing is a fault"
    assert json.loads(sc.strip_jsonc('{"a": "x//y", /* c */ "b": [1,], // d\n}')) == {
        "a": "x//y",
        "b": [1],
    }
    if shutil.which("check-jsonschema"):
        (tmp_path / "s").mkdir()
        (tmp_path / "shared/schemas").mkdir(parents=True)
        (tmp_path / "shared/schemas/a.json").write_text(
            '{"type": "object", "required": ["name"]}'
        )
        (tmp_path / "services/x").mkdir(parents=True)
        (tmp_path / "services/x/wrangler.jsonc").write_text("{ // no name\n}")
        assert sc.validate(tmp_path, {"services/x/wrangler.jsonc": "a.json"})
