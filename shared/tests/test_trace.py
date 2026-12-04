"""The backward trace of the requirements (requirements/requirements-model.md, rule 11).

The logic is in mise-tasks/requirements/trace_tool.py, a function of its inputs; each
companion test feeds it a deliberately wrong input.
"""

import functools
import shutil
import subprocess
import sys
import uuid
from concurrent.futures import ThreadPoolExecutor

import pytest
import sysml_reader
import trace_tool as tt
from sysml_model import ROOT, requirement_docs, sources, verifications
from sysml_reader import export_model as export_directory
from sysml_reader import requirement_names

DECISION = {"kind": "decision", "decision": "2026-11-28-one-way-doors"}
RECORD = """---
type: work-item
state: open
owner: enabling
author: enabling / instance-1 (sonnet) from .github
created: "2026-12-03"
{}
---

# A title

## Description

Text.

## Log

- 2026-12-03T00:00Z opened
"""
STEM = "2026-12-03-a-title"
NAMES = {"modelValid", "R1"}


@functools.cache
def run_trace(*args):
    """The task on the real model, once per arguments and process: every call is the same run."""
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/requirements/trace_tool.py"),
            *args,
        ],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


# ---- everyRequirementHasSource ------------------------------------------------------


def test_every_requirement_has_source(model, tmp_path, monkeypatch, capsys):
    names = {e.get("declaredName") for e in model.values()}
    assert {"Source", "Applicability", "Example", "ApplicabilityKind"} <= names
    assert run_over_fixture(tmp_path, monkeypatch, FIXTURE_SOURCE) == 0
    assert capsys.readouterr().err == ""
    faults, _ = tt.source_faults(set(requirement_docs(model)), sources(model))
    assert not faults, faults
    result = run_trace()
    assert result.returncode == 0, result.stdout + result.stderr


def test_every_requirement_has_source_detects_violation(tmp_path, monkeypatch, capsys):
    assert run_over_fixture(tmp_path, monkeypatch, "") == 1
    assert "R1: no source" in capsys.readouterr().err

    def faults(found, requirements=("R1",)):
        return tt.source_faults(set(requirements), found)

    assert faults({"R1": [DECISION]}) == ([], [])
    clause = {
        "kind": "clause",
        "standard": "ISO/IEC/IEEE 29148:2018",
        "clause": "5.2.5",
    }
    assert faults({"R1": [clause]}) == ([], [])
    assert faults({"R1": [{"kind": "stakeholder", "stakeholder": "SR-12"}]}) == ([], [])
    assert faults({})[0], "no source"
    assert faults({"R1": [{"kind": "opinion"}]})[0]
    assert faults({"R1": [{"kind": "clause", "clause": "5.2.5"}]})[0], "no standard"
    assert faults({"R1": [{**clause, "clause": "The system shall"}]})[0], "text"
    for number in ("A.2", "A.2.1", "A2", "5.2.5(b)", "6.4.11"):
        assert faults({"R1": [{**clause, "clause": number}]}) == ([], []), number
    uuid = "f6f7737f-25a9-4317-8de2-09bf59f29b5b"
    assert faults({"R1": [{**clause, "clause": uuid}]}) == ([], []), "an activity id"
    assert faults({"R1": [{**clause, "clause": uuid[:-1]}]})[0], "a cut id"
    for number in ("A.", ".2", "AA.2", "A.2.", "A..2"):
        assert faults({"R1": [{**clause, "clause": number}]})[0], number
    adr = {"kind": "adr", "adr": "0015"}
    assert faults({"R1": [adr]}) == ([], [])
    assert tt.source_faults({"R1"}, {"R1": [adr]}, {"0015"}) == ([], [])
    assert tt.source_faults({"R1"}, {"R1": [adr]}, {"0001"})[0], "no such ADR"
    assert faults({"R1": [{"kind": "adr", "adr": "15"}]})[0], "not four digits"
    assert faults({"R1": [{"kind": "adr"}]})[0], "no adr"
    assert faults({"R1": [{**adr, "decision": "2026-11-28-one-way-doors"}]})[0], (
        "a field of another kind"
    )
    assert faults({"R1": [{"kind": "decision", "decision": "one-way-doors"}]})[0]
    assert faults({"R1": [{"kind": "decision"}]})[0], "no decision"
    assert faults({"R1": [{**DECISION, "standard": "ISO"}]})[0], (
        "a field of another kind"
    )
    assert faults({"R1": [DECISION], "R9": [DECISION]})[0], "not a requirement"
    unknown = faults({"R1": [{"kind": "decision", "decision": "unknown"}]})
    assert unknown[0] == [] and unknown[1], "unknown only warns"
    assert tt.source_faults(
        {"R1"}, {"R1": [{"kind": "decision", "decision": "unknown"}]}
    )
    export_key_follows_the_content(tmp_path / "keys")
    adr_numbers_read_the_directory_of_the_repository(tmp_path / "numbers")
    adr_source_is_read_from_the_model(tmp_path / "model", monkeypatch, capsys)
    strict = run_trace("--strict")
    assert strict.returncode == (1 if "warning" in run_trace().stdout else 0)


def export_key_follows_the_content(tmp_path):
    """The kept export of a directory is found by every input: a changed or renamed file, or
    another pinned pilot, is another key."""
    folder = tmp_path / "model"
    folder.mkdir(parents=True)
    (folder / "a.sysml").write_text("package A {}")
    key = sysml_reader._export_key(ROOT.parent, folder)
    assert sysml_reader._export_key(ROOT.parent, folder) == key
    (folder / "a.sysml").write_text("package B {}")
    changed = sysml_reader._export_key(ROOT.parent, folder)
    assert changed != key
    (folder / "a.sysml").rename(folder / "b.sysml")
    assert sysml_reader._export_key(ROOT.parent, folder) != changed
    with pytest.MonkeyPatch.context() as patch:
        patch.setenv("SYSML_PILOT_SHA256", "other")
        assert sysml_reader._export_key(ROOT.parent, folder) != changed


def adr_numbers_read_the_directory_of_the_repository(tmp_path):
    assert tt.adr_numbers(tmp_path, "docs/adr") is None
    folder = tmp_path / "docs" / "adr"
    folder.mkdir(parents=True)
    (folder / "0015-cache.md").write_text("x")
    (folder / "README.md").write_text("x")
    (folder / "15-short.md").write_text("x")
    assert tt.adr_numbers(tmp_path, "docs/adr") == {"0015"}


def adr_source_is_read_from_the_model(tmp_path, monkeypatch, capsys):
    source = ADR_SOURCE
    monkeypatch.setattr(tt.work_tool, "read_records", lambda root: [])
    model = fixture_model(tmp_path, source)
    assert tt.run(ROOT, False, model, "no-such-directory") == 0
    folder = ROOT / ".cache" / f"adr-fixture-{uuid.uuid4().hex}"
    folder.mkdir(parents=True, exist_ok=True)
    try:
        (folder / "0001-other.md").write_text("x")
        assert tt.run(ROOT, False, model, str(folder.relative_to(ROOT))) == 1
        assert "adr 0015 is not an ADR of this repository" in capsys.readouterr().err
        (folder / "0015-cache.md").write_text("x")
        assert tt.run(ROOT, False, model, str(folder.relative_to(ROOT))) == 0
    finally:
        for path in folder.iterdir():
            path.unlink()
        folder.rmdir()


# ---- everyVerificationNamesRequirement ------------------------------------------------


def test_every_verification_names_requirement(model):
    names = requirement_names(model)
    assert not tt.verification_faults(verifications(model), names)


def test_every_verification_names_requirement_detects_violation():
    assert tt.verification_faults({"test_a": {"R1"}}, NAMES) == []
    assert tt.verification_faults({"test_a": set()}, NAMES)
    assert tt.verification_faults({"test_a": {"R9"}}, NAMES)


# ---- everyWorkItemSatisfiesRequirement ------------------------------------------------


def test_every_work_item_satisfies_requirement(model):
    import work_tool

    # The records of this folder in the one backlog of the monorepo.
    records = [
        (stem, text)
        for stem, text in work_tool.read_records(ROOT.parent)
        if "\nscope: shared\n" in text
    ]
    assert records, "no work record"
    assert not tt.work_faults(records, requirement_names(model))


def test_every_work_item_satisfies_requirement_detects_violation():
    def faults(front, text=RECORD):
        return tt.work_faults([(STEM, text.format(front))], NAMES)

    assert faults("satisfies: [modelValid]") == []
    assert faults("satisfies: [modelValid, R1]") == []
    assert faults('satisfies: none\nsatisfies-reason: "a platform setting"') == []
    assert faults("")
    assert faults("satisfies: none")
    assert faults("satisfies: [gone]")
    assert faults("satisfies: modelValid")
    assert faults("", RECORD.replace("work-item", "problem-report")) == []


# ---- the model directory is a parameter; the library holds the markers ----------------

FIXTURE = """package Fixture {{
    private import Traceability::*;
    requirement <'R1'> thing {{
        doc /* A thing shall hold. */
        {source}
    }}
}}
"""
FIXTURE_SOURCE = (
    '@Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }'
)


ADR_SOURCE = '@Source { kind = SourceKind::adr; adr = "0015"; }'


@pytest.fixture(scope="module", autouse=True)
def fixture_exports(tmp_path_factory):
    """The exports of the fixture models, which the tests below need, run together: each is a
    pilot run of tens of seconds, and the exports are kept by the content of their files."""
    directories = [
        fixture_model(tmp_path_factory.mktemp("fixture"), source)
        for source in (FIXTURE_SOURCE, "", ADR_SOURCE)
    ]
    with ThreadPoolExecutor(len(directories)) as pool:
        list(pool.map(lambda d: export_directory(d, root=ROOT), directories))


def fixture_model(tmp_path, source):
    """A model directory of its own, with the library and one requirement."""
    directory = tmp_path / "other-model"
    directory.mkdir(parents=True)
    shutil.copy(ROOT / "requirements" / "traceability.sysml", directory)
    (directory / "thing.sysml").write_text(FIXTURE.format(source=source))
    return str(directory)


def run_over_fixture(tmp_path, monkeypatch, source):
    """tt.run over a model directory other than requirements/, and its exit code."""
    monkeypatch.setattr(tt.work_tool, "read_records", lambda root: [])
    return tt.run(ROOT, False, fixture_model(tmp_path, source))
