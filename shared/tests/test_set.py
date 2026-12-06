"""The requirements as a set: concerns, assumptions, records of verifications that are no test,
duplicates, thresholds and the baseline (requirements/requirements-model.md, rules 16 to 21).

The logic is in mise-tasks/requirements/set_tool.py, a function of its inputs; each companion
test feeds it a deliberately wrong input.
"""

import datetime
import functools
import subprocess
import sys

import set_tool as st
from sysml_model import (
    ROOT,
    requirement_docs,
    thresholds,
    verification_methods,
    verifications,
)
from sysml_reader import (
    assumptions,
    characteristics,
    concerns,
    framed_concerns,
)

TODAY = datetime.date(2026, 12, 6)
WORDS = "The founder wants this to hold"
ONE = {"c": {"doc": WORDS, "stakeholders": ["Founder"]}}


@functools.cache
def run_set(*args):
    """The task on the real model, once per arguments and process."""
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/requirements/set_tool.py"),
            "check",
            *args,
        ],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


def facts(model):
    return st.model_facts(model)


# ---- everyConcernIsFramedByARequirement -----------------------------------------------


def test_every_concern_is_framed_by_a_requirement(model):
    declared = concerns(model)
    assert declared, "the model holds no concern"
    assert not st.concern_faults(declared, framed_concerns(model))
    assert all(c["stakeholders"] == [c["stakeholders"][0]] for c in declared.values())


def test_every_concern_is_framed_by_a_requirement_detects_violation():
    assert st.concern_faults(ONE, {"r": ["c"]}) == []
    assert st.concern_faults(ONE, {"r": [None]}), "framed by nothing real"
    assert st.concern_faults(ONE, {}), "no requirement frames it"
    assert st.concern_faults({"c": {**ONE["c"], "stakeholders": []}}, {"r": ["c"]})
    assert st.concern_faults({"c": {**ONE["c"], "stakeholders": [None]}}, {"r": ["c"]})
    assert st.concern_faults({"c": {**ONE["c"], "doc": "Too short"}}, {"r": ["c"]})


# ---- everyRequirementFramesAConcern ---------------------------------------------------


def test_every_requirement_frames_a_concern(model):
    unframed = st.read_unframed(ROOT / "requirements" / st.UNFRAMED_FILE)
    assert unframed is not None
    docs = requirement_docs(model)
    assert not st.framing_faults(set(docs), framed_concerns(model), unframed)
    result = run_set()
    assert result.returncode == 0, result.stdout + result.stderr


def test_every_requirement_frames_a_concern_detects_violation():
    def faults(framed, unframed=()):
        return st.framing_faults({"r"}, {"r": framed}, set(unframed))

    assert faults(["c"]) == []
    assert faults([], ["r"]) == []
    assert faults([]), "a new requirement frames nothing"
    assert faults([None]), "`frame concern x;` declares a concern"
    assert faults(["c"], ["r"]), "frames a concern and is still listed"
    assert st.framing_faults({"r"}, {"r": ["c"]}, {"gone"}), "listed, not a requirement"


# ---- theListOfUnframedRequirementsOnlyShrinks -----------------------------------------


def test_the_list_of_unframed_requirements_only_shrinks(model, tmp_path):
    docs = requirement_docs(model)
    framed = framed_concerns(model)
    path = ROOT / "requirements" / st.UNFRAMED_FILE
    held = st.read_unframed(path)
    assert st.next_unframed(set(docs), framed, held) == held
    assert path.read_text() == st.render_unframed(held)
    assert set(held) <= set(docs)
    assert all(not any(framed.get(n, [])) for n in held)
    other = tmp_path / "unframed.toml"
    assert st.read_unframed(other) is None
    other.write_text(st.render_unframed(["a", "b"]))
    assert st.read_unframed(other) == ["a", "b"]


def test_the_list_of_unframed_requirements_only_shrinks_detects_violation():
    assert st.growth_faults(["a", "b"], ["a"], "f") == []
    assert st.growth_faults(["a"], ["a", "b"], "f"), "a name gained"
    assert st.growth_faults(None, ["a", "b"], "f") == [], "no earlier list"
    framed = {"a": ["c"]}
    assert st.next_unframed({"a", "b", "n"}, framed, ["a", "b"]) == ["b"]
    assert st.next_unframed({"a", "b", "n"}, framed, None) == ["b", "n"]
    assert st.next_unframed({"a", "n"}, {}, ["a"]) == ["a"], "a new one is not added"


# ---- anAssumptionIsAStatementAndNeverARequirement -------------------------------------


def test_an_assumption_is_a_statement_and_never_a_requirement(model):
    held = assumptions(model)
    assert any(held.values()), "the model holds no assumption"
    assert not st.assumption_faults(held)


def test_an_assumption_is_a_statement_and_never_a_requirement_detects_violation():
    def faults(*docs, names=()):
        held = [
            {"name": names[i] if i < len(names) else None, "doc": d}
            for i, d in enumerate(docs)
        ]
        return st.assumption_faults({"r": held})

    assert faults("The base is reachable from the checkout") == []
    assert faults("Too short"), "two words"
    assert faults(""), "no words"
    assert faults("The tool shall run before the merge"), "an obligation"
    assert faults("The tool SHALL run before the merge"), "any case"
    assert faults("a b c d", "e f g h", names=("x", "x")), "one name twice"
    assert faults("a b c d", "e f g h", names=("x", "y")) == []


# ---- aVerificationThatIsNotATestHasARecord --------------------------------------------

RECORD = """---
requirement: r
method: inspection
date: 2026-12-01
result: pass
holds: The reviewer read the page and found it whole
---
Text.
"""


def test_a_verification_that_is_not_a_test_has_a_record(model, tmp_path):
    methods = verification_methods(model)
    assert set(methods) == set(verifications(model))
    folder = ROOT / "requirements" / "records"
    records = st.read_records(folder)
    assert not st.method_faults(methods, verifications(model), records, TODAY)
    assert st.read_records(tmp_path / "none") == {}
    (tmp_path / "README.md").write_text("x")
    (tmp_path / "inspection_r.md").write_text(RECORD)
    assert set(st.read_records(tmp_path)) == {"inspection_r"}

    methods = verification_methods(model)
    path = ROOT / "requirements" / st.INSPECTIONS_FILE
    held = st.read_inspections(path)
    assert held is not None
    records = st.read_records(ROOT / "requirements" / "records")
    assert st.next_inspections(methods, records, held) == held
    assert path.read_text() == st.render_inspections(held)
    assert not st.method_faults(methods, verifications(model), records, TODAY, held)
    other = tmp_path / st.INSPECTIONS_FILE
    assert st.read_inspections(other) is None
    other.write_text(st.render_inspections(["inspection_a"]))
    assert st.read_inspections(other) == ["inspection_a"]


def test_a_verification_that_is_not_a_test_has_a_record_detects_violation():
    def faults(text, name="inspection_r", method="inspection", verified=("r",)):
        records = {} if text is None else {name: text}
        return st.method_faults({name: method}, {name: set(verified)}, records, TODAY)

    assert faults(RECORD) == []
    assert faults(None), "no record"
    assert faults("no front matter"), "no front matter"
    assert faults(RECORD.replace("result: pass", "result: fail"))
    assert faults(RECORD.replace("requirement: r", "requirement: z")), (
        "other requirement"
    )
    assert faults(RECORD.replace("method: inspection", "method: analysis"))
    assert faults(RECORD.replace("2026-12-01", "2027-01-01")), "a date to come"
    assert faults(RECORD.replace("2026-12-01", "yesterday"))
    assert faults(
        RECORD.replace(
            "holds: The reviewer read the page and found it whole", "holds: ok"
        )
    )
    assert faults(RECORD.replace("date: 2026-12-01\n", "")), "no date"
    assert faults(RECORD, name="check_r"), "named like no method"
    assert faults(RECORD, method="review"), "no such method"
    assert faults(RECORD, name="test_r", method="test"), "a test with a record"
    assert st.method_faults({"test_r": "test"}, {"test_r": {"r"}}, {}, TODAY) == []
    assert st.method_faults({}, {}, {"inspection_gone": RECORD}, TODAY), "orphan record"
    assert st.front_matter("---\na: b\n") is None

    def faults_listed(pending, records=None, name="inspection_r", method="inspection"):
        return st.method_faults(
            {name: method},
            {name: {"r"}},
            {} if records is None else records,
            TODAY,
            pending,
        )

    assert faults_listed([]), "no record and not listed"
    assert faults_listed(["inspection_r"]) == [], "listed, so no record is due"
    assert faults_listed(["inspection_r"], {"inspection_r": RECORD}), (
        "listed with a record"
    )
    assert faults_listed(["inspection_gone"], {"inspection_r": RECORD}), (
        "listed, no verification"
    )
    assert faults_listed(["test_r"], name="test_r", method="test"), (
        "a test is no inspection"
    )
    assert st.growth_faults(["a"], ["a", "b"], st.INSPECTIONS_FILE), "a name gained"
    methods = {
        "inspection_a": "inspection",
        "inspection_b": "analysis",
        "test_c": "test",
    }
    assert st.next_inspections(methods, {}, None) == ["inspection_a", "inspection_b"]
    assert st.next_inspections(methods, {"inspection_a": RECORD}, None) == [
        "inspection_b"
    ]
    assert st.next_inspections(methods, {}, ["inspection_a"]) == ["inspection_a"], (
        "a new one is not added"
    )


# ---- noTwoRequirementsStateTheSame ----------------------------------------------------


def test_no_two_requirements_state_the_same(model):
    assert not st.duplicate_faults(requirement_docs(model))
    value, unit = thresholds(model)["noTwoRequirementsStateTheSame"][
        "maxStatementSimilarityPercent"
    ]
    assert int(value) == st.SAME_PERCENT and unit is None


def test_no_two_requirements_state_the_same_detects_violation():
    a = "The tool shall list every open item of the repository by its name."
    assert st.duplicate_faults({"a": a, "b": "The gate shall refuse a merge."}) == []
    assert st.duplicate_faults({"a": a, "b": a.upper().replace(".", " ,")}), (
        "same words"
    )
    assert st.duplicate_faults({"a": a, "b": a.replace("name", "names")}), (
        "almost the same"
    )
    assert st.duplicate_faults({"a": a, "b": a, "c": "The gate shall refuse."})


# ---- noTwoRequirementsSetDifferentValuesOfOneThreshold --------------------------------


def test_no_two_requirements_set_different_values_of_one_threshold(model):
    assert not st.threshold_faults(thresholds(model))


def test_no_two_requirements_set_different_values_of_one_threshold_detects_violation():
    same = {"a": {"maxTime": ("5", "s")}, "b": {"maxTime": ("5", "s")}}
    assert st.threshold_faults(same) == []
    assert st.threshold_faults({**same, "b": {"maxTime": ("6", "s")}}), "another value"
    assert st.threshold_faults({**same, "b": {"maxTime": ("5", "ms")}}), "another unit"
    assert st.threshold_faults(
        {"a": {"minSize": ("5", None)}, "b": {"maxSize": ("4", None)}}
    )
    assert (
        st.threshold_faults(
            {"a": {"minSize": ("4", None)}, "b": {"maxSize": ("5", None)}}
        )
        == []
    )
    assert (
        st.threshold_faults(
            {"a": {"minSize": ("9", "s")}, "b": {"maxSize": ("5", "ms")}}
        )
        == []
    )


# ---- aBaselinedRequirementMatchesItsDigest --------------------------------------------


def test_a_baselined_requirement_matches_its_digest(model):
    docs, found, _framed, _held, _thresholds, digests = facts(model)
    status = st.statuses({n: found.get(n, []) for n in docs})
    entries = st.read_baseline(ROOT / "requirements" / st.BASELINE_FILE)
    assert entries is not None
    decisions = st.decision_ids(ROOT.parent / "architecture" / "decisions")
    assert not st.baseline_faults(status, digests, entries, decisions)
    assert (
        st.render_baseline(entries)
        == (ROOT / "requirements" / st.BASELINE_FILE).read_text()
    )
    assert set(digests) == set(docs)
    assert set(status.values()) <= set(st.METHODS) | {
        "proposed",
        "approved",
        "baselined",
    }
    assert characteristics(model)


def test_a_baselined_requirement_matches_its_digest_detects_violation():
    entry = {"digest": "d1", "decision": "2026-12-06-yes"}
    ids = {"2026-12-06-yes"}
    ok = ({"r": "baselined"}, {"r": "d1"}, {"r": entry}, ids)
    assert st.baseline_faults(*ok) == []
    assert st.baseline_faults({"r": "approved"}, {"r": "d1"}, {}, ids) == []
    assert st.baseline_faults({"r": "baselined"}, {"r": "d1"}, {}, ids), "not listed"
    assert st.baseline_faults({"r": "baselined"}, {"r": "d2"}, {"r": entry}, ids), (
        "changed"
    )
    assert st.baseline_faults({"r": "approved"}, {"r": "d1"}, {"r": entry}, ids), (
        "not baselined"
    )
    assert st.baseline_faults(*ok[:3], {"2026-01-01-other"}), "no such decision"
    assert st.baseline_faults(*ok[:3], None) == [], "no directory to look in"
    assert st.baseline_faults(ok[0], ok[1], {"r": {**entry, "decision": None}}, ids)
    assert st.baseline_faults(ok[0], ok[1], {"r": {**entry, "decision": "yes"}}, ids)

    def digest(statement="A tool shall work.", status="proposed", frames=("c",)):
        return st.requirement_digest(
            "r",
            {"r": statement},
            {"r": {"maxTime": ("5", "s")}},
            {"r": [{"name": None, "doc": "A condition holds"}]},
            {"r": list(frames)},
            {"r": [{"kind": "decision"}]},
            {"r": [{"rationale": "Because it is so", "status": status}]},
        )

    assert digest() == digest(status="baselined"), "the status is not part of the text"
    assert digest() == digest(statement="A  tool\n shall work.")
    assert digest() != digest(statement="A tool shall rest.")
    assert digest() != digest(frames=("d",))


# ---- theBaselineChangesOnlyWithADecisionOfTheFounder ----------------------------------


def test_the_baseline_changes_only_with_a_decision_of_the_founder(model, tmp_path):
    result = run_set()
    assert result.returncode == 0, result.stdout + result.stderr
    assert st.next_baseline({}, {}, None, None) == {}
    assert st.parse_baseline(st.render_baseline({"r": ENTRY})) == {"r": ENTRY}
    repository = tmp_path / "repository"
    (repository / "requirements").mkdir(parents=True)
    git = [
        "git",
        "-c",
        "commit.gpgsign=false",
        "-c",
        "user.name=t",
        "-c",
        "user.email=t@t",
    ]
    subprocess.run([*git, "init", "-q", "-b", "main"], cwd=repository, check=True)
    (repository / "requirements" / "baseline.toml").write_text(st.render_baseline({}))
    subprocess.run([*git, "add", "."], cwd=repository, check=True)
    subprocess.run([*git, "commit", "-q", "-m", "x"], cwd=repository, check=True)
    base = st.base_revision(repository, "main")
    assert base
    (repository / "requirements" / "baseline.toml").write_text(
        st.render_baseline({"r": ENTRY})
    )
    assert st.text_at(repository, base, repository / "requirements" / "baseline.toml")
    assert st.text_at(repository, base, repository / "requirements" / "no.toml") is None
    assert "requirements/baseline.toml" in st.changed_paths(repository, base)
    assert st.base_revision(repository, "no-such-revision") is None


ENTRY = {"digest": "d1", "decision": "2026-12-06-yes"}
FOLDER = "architecture/decisions"


def test_the_baseline_changes_only_with_a_decision_of_the_founder_detects_violation():
    changed = {f"{FOLDER}/2026-12-06-yes.md", "shared/requirements/baseline.toml"}
    assert st.baseline_change_faults({}, {"r": ENTRY}, changed, FOLDER) == []
    assert st.baseline_change_faults({}, {"r": ENTRY}, set(), FOLDER), "no decision"
    assert st.baseline_change_faults({}, {"r": ENTRY}, {f"{FOLDER}/other.md"}, FOLDER)
    assert st.baseline_change_faults({"r": ENTRY}, {"r": ENTRY}, set(), FOLDER) == []
    assert st.baseline_change_faults({"r": ENTRY}, {}, set(), FOLDER), "an entry leaves"
    assert st.baseline_change_faults({"r": ENTRY}, {}, changed, FOLDER) == []
    assert st.baseline_change_faults(None, {"r": ENTRY}, set(), FOLDER) == []
    new = {"r": {**ENTRY, "digest": "d2"}}
    assert st.baseline_change_faults({"r": ENTRY}, new, set(), FOLDER), (
        "a changed digest"
    )
    try:
        st.next_baseline({"r": "baselined"}, {"r": "d2"}, {"r": ENTRY}, None)
    except ValueError:
        pass
    else:
        raise AssertionError("a changed entry needs a decision")
    assert st.next_baseline({"r": "baselined"}, {"r": "d1"}, {"r": ENTRY}, None) == {
        "r": ENTRY
    }
    assert st.next_baseline(
        {"r": "baselined"}, {"r": "d2"}, {"r": ENTRY}, "2026-12-07-yes"
    ) == {"r": {"digest": "d2", "decision": "2026-12-07-yes"}}
