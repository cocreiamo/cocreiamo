"""The language of requirement text, the attributes of a requirement, the view of the
requirements and the four values of applicability (requirements/requirements-model.md,
rules 13 to 15).

The logic is in mise-tasks/requirements/, a function of its inputs; each companion test
feeds it a deliberately wrong input.
"""

import subprocess
import sys

import language_tool as lt
import trace_tool as tt
import view_tool as vt
from sysml_model import ROOT, enumeration_values, requirement_docs, sources
from sysml_reader import characteristics, kebab_to_camel, names_in_directory

GOOD = "A tool shall fault a text that a test cannot decide."


def task(name, *args):
    return subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks" / "requirements" / f"{name}_tool.py"),
            *args,
        ],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )


# ---- requirementTextAvoidsVagueLanguage -------------------------------------------


def test_requirement_text_avoids_vague_language(model):
    allow = lt.read_allow(ROOT / "requirements" / "language-allow.toml")
    faults = lt.language_faults(requirement_docs(model), allow)
    assert not faults, faults
    assert lt.findings(GOOD) == []
    result = task("language")
    assert result.returncode == 0, result.stdout + result.stderr


def test_requirement_text_avoids_vague_language_detects_violation(tmp_path):
    allow_entry_needs_a_reason(tmp_path)

    def rules(text):
        return {rule for rule, _ in lt.findings(text)}

    assert rules("The tool shall be fast.") == {"vague"}
    assert rules("The tool shall run, if possible, daily.") == {"escape"}
    assert rules("The tool shall run, as appropriate.") >= {"escape", "vague"}
    assert rules("The tool shall list the TBD items.") == {"undetermined"}
    assert rules("The tool lists the items.") == {"no-shall"}
    assert rules("The tool shall list and shall count the items.") == {"many-shall"}
    assert rules("An item shall be listed.") == {"passive"}
    assert rules("An item shall not be deleted.") == {"passive"}
    assert rules("An item shall be listed by the tool.") == set()
    assert rules("The tool shall be a fault on a bad item.") == set()
    assert rules("The tool shall read the\n * multi-line\n * text.") == set()
    # A whole word only: "customer" holds no vague term.
    assert rules("The tool shall list a customer.") == set()
    docs = {"a": "The tool shall be fast."}
    assert lt.language_faults(docs, [])
    reason = "The speed is stated by a number held elsewhere"
    lifted = {"requirement": "a", "rule": "vague", "reason": reason}
    assert lt.language_faults(docs, [(lifted, [])]) == []
    assert lt.language_faults(docs, [({**lifted, "term": "fast"}, [])]) == []
    assert lt.language_faults(docs, [({**lifted, "term": "easy"}, [])]), "wrong term"
    assert lt.language_faults(GOOD_DOCS, [(lifted, [])]), "stale entry"
    assert lt.language_faults(GOOD_DOCS, [({**lifted, "requirement": "z"}, [])])


GOOD_DOCS = {"a": GOOD}


def allow_entry_needs_a_reason(tmp_path):
    path = tmp_path / "allow.toml"
    assert lt.read_allow(path) == []
    path.write_text(
        '[[allow]]\nrequirement = "a"\nrule = "vague"\nreason = "too short"\n'
    )
    ((entry, faults),) = lt.read_allow(path)
    assert faults and entry["rule"] == "vague"
    docs = {"a": "The tool shall be fast."}
    assert lt.language_faults(docs, lt.read_allow(path))
    path.write_text(
        '[[allow]]\nrequirement = "a"\nrule = "nonsense"\nreason = "x y z w"\n'
    )
    assert lt.read_allow(path)[0][1]


# ---- requirementsCarryTheirAttributes ----------------------------------------------

WHY = "Because the founder decided it"
ATTR = {"type": "quality", "rationale": WHY}


def test_requirements_carry_their_attributes(model):
    names = set(requirement_docs(model))
    found = characteristics(model)
    risks = tt.risk_ids(ROOT, "risks")
    assert not tt.attribute_faults(names, found, risks, required=True)
    for fields in (f for held in found.values() for f in held):
        assert fields["type"] in tt.TYPES
    result = task("trace", "--require-attributes")
    assert result.returncode == 0, result.stdout + result.stderr
    assert names_in_directory(ROOT, "no-such-directory") == set()
    assert kebab_to_camel("every-requirement-has-source") == "everyRequirementHasSource"


def test_requirements_carry_their_attributes_detects_violation(tmp_path):
    def faults(fields, required=False, risks=None):
        found = {"r": [fields]} if fields is not None else {}
        return tt.attribute_faults({"r"}, found, risks, required)

    assert faults(ATTR, required=True) == []
    assert faults(None) == [], "an old requirement passes without the opt-in"
    assert faults(None, required=True), "the opt-in needs the attributes"
    assert faults({"type": "quality"}, required=True), "no rationale"
    assert faults({"rationale": WHY}, required=True), "no type"
    assert faults({**ATTR, "rationale": "Too short"}), "rationale of two words"
    assert faults({**ATTR, "type": "wish"}), "no such type"
    for kind in tt.TYPES:
        assert faults({**ATTR, "type": kind}) == []
    for priority in tt.PRIORITIES:
        assert faults({**ATTR, "priority": priority}) == []
    assert faults({**ATTR, "priority": "urgent"}), "no such priority"
    for stability in tt.STABILITIES:
        assert faults({**ATTR, "stability": stability}) == []
    assert faults({**ATTR, "stability": "firm"}), "no such stability"
    for status in tt.STATUSES:
        assert faults({**ATTR, "status": status}) == []
    assert faults({**ATTR, "status": "final"}), "no such status"
    assert faults({**ATTR, "risk": "Risk 1"}), "not an id"
    assert faults({**ATTR, "risk": "leaked-key"}) == [], "nothing to look in"
    assert faults({**ATTR, "risk": "leaked-key"}, risks={"leaked-key"}) == []
    assert faults({**ATTR, "risk": "leaked-key"}, risks={"other"}), "no such record"
    assert tt.attribute_faults({"r"}, {"r": [ATTR], "x": [ATTR]}), "not a requirement"
    assert tt.attribute_faults({"r"}, {"r": [ATTR, ATTR]}), "two markers"
    assert tt.risk_ids(tmp_path, "risks") is None
    (tmp_path / "risks").mkdir()
    (tmp_path / "risks" / "README.md").write_text("x")
    (tmp_path / "risks" / "leaked-key.md").write_text("x")
    assert tt.risk_ids(tmp_path, "risks") == {"leaked-key"}
    stakeholder_requirements_are_the_files_of_their_directory(tmp_path / "s")


def stakeholder_requirements_are_the_files_of_their_directory(tmp_path):
    folder = tmp_path / "model" / "stakeholder"
    folder.mkdir(parents=True)
    (folder / "assumptions-fit-one-person.sysml").write_text("x")
    assert names_in_directory(tmp_path, "model/stakeholder") == {
        "assumptionsFitOnePerson"
    }


# ---- requirementViewIsGeneratedFromTheModel -----------------------------------------


def test_requirement_view_is_generated_from_the_model(model, tmp_path):
    out = tmp_path / "view.md"
    result = task("view", "--output", str(out))
    assert result.returncode == 0, result.stdout + result.stderr
    text = out.read_text()
    docs = requirement_docs(model)
    assert text.startswith("# System requirements specification (view)")
    assert all(f"### {name}" in text for name in docs)
    assert "- Rationale:" in text and "- Verified by:" in text
    assert vt.render("T", {}, {}, {}, {}).startswith("# T")


def test_requirement_view_is_generated_from_the_model_detects_violation():
    docs = {"a": "A tool shall work.", "b": "A tool shall rest.", "c": "x shall y."}
    text = vt.render(
        "T",
        docs,
        {"a": [{"kind": "decision", "decision": "2026-01-01-x"}]},
        {
            "a": [{"type": "quality", "rationale": WHY, "priority": "essential"}],
            "b": [{"type": "functional"}],
        },
        {"test_a": {"a"}},
    )
    assert text.index("Functional requirements") < text.index("Quality requirements")
    assert text.index("Quality requirements") < text.index("no type")
    assert "- Sources: decision 2026-01-01-x" in text
    assert "- Verified by: test_a" in text
    assert "- Priority: essential" in text
    assert "### c" in text.split("no type")[1]
    assert vt.select(docs, {"a"}, "strs") == {"a": docs["a"]}
    assert set(vt.select(docs, {"a"}, "syrs")) == {"b", "c"}
    clause = {"kind": "clause", "standard": "S", "clause": "1.2"}
    assert vt.describe_source(clause) == "S clause 1.2"


# ---- applicabilityKindsAreFour -------------------------------------------------------


def test_applicability_kinds_are_four(model):
    assert enumeration_values(model, "ApplicabilityKind") == {
        "applies",
        "tailored",
        "notApplicable",
        "toDecide",
    }
    assert enumeration_values(model, "RequirementType") == set(tt.TYPES)
    assert enumeration_values(model, "Priority") == set(tt.PRIORITIES)
    assert enumeration_values(model, "Stability") == set(tt.STABILITIES)
    assert enumeration_values(model, "RequirementStatus") == set(tt.STATUSES)


def test_applicability_kinds_are_four_detects_violation():
    assert enumeration_values({}, "ApplicabilityKind") is None
    assert sources({}) == {}
