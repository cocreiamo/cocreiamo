"""Traceability between the requirements model and the tests.

The model is read through the JSON export of the SysML v2 Pilot Implementation,
never by parsing the text ourselves.
"""

import ast
import tomllib

import generators
from sysml_model import (
    MOMENTS,
    ROOT,
    children,
    export_model,
    is_requirement,
    moments,
    names_of_tests,
    verifications,
)
from sysml_model import identifier as name_of

PENDING = ROOT / "tests" / "pending.toml"


def unverified(model, verified):
    """Short names of the requirements that no verification reaches."""

    def is_verified(requirement):
        if requirement["@id"] in verified:
            return True
        nested = [c for c in children(model, requirement) if is_requirement(model, c)]
        return bool(nested) and all(is_verified(c) for c in nested)

    return sorted(
        name_of(r)
        for r in model.values()
        if is_requirement(model, r) and not is_verified(r)
    )


def trace_faults(names, tests, pending):
    """`names` are the verifications of the model, `tests` the written tests
    and `pending` the listed ones: every verification is a test of the same
    name, or is listed as pending."""
    faults = []
    if names - tests - pending:
        faults.append(f"verifications with no test: {sorted(names - tests - pending)}")
    if tests - names:
        faults.append(f"tests that verify nothing: {sorted(tests - names)}")
    if pending & tests:
        faults.append(f"written tests listed as pending: {sorted(pending & tests)}")
    if pending - names:
        faults.append(f"pending entries not in the model: {sorted(pending - names)}")
    return faults


def test_every_requirement_verified():
    model = export_model()
    found = verifications(model)
    names = set(found)
    assert any(is_requirement(model, e) for e in model.values()), "no requirement"
    assert not unverified(model, set().union(*found.values()))

    tests = names_of_tests(names)
    pending = set(tomllib.loads(PENDING.read_text())["pending"])
    assert not trace_faults(names, tests, pending)
    # The list is generated, so it is also exactly the computed one.
    assert PENDING.read_text() == generators.render_pending(names, tests), (
        "tests/pending.toml is out of date: run `mise run generate`"
    )


def test_every_requirement_verified_detects_violation():
    model = export_model()
    found = verifications(model)
    names = set(found)
    tests = names_of_tests(names)
    pending = set(tomllib.loads(PENDING.read_text())["pending"])
    written = next(iter(tests))

    # With no verification at all, every requirement is reported.
    assert unverified(model, set())

    assert trace_faults(names | {"test_not_written"}, tests, pending)
    assert trace_faults(names - {written}, tests, pending)
    assert trace_faults(names, tests, pending | {written})
    assert trace_faults(names, tests, pending | {"test_not_in_the_model"})


def moment_faults(marks, numbered):
    """`marks` is [(type of the marked element, its name, its id, the moments
    its marker names)]; `numbered` {id: short name} of the requirements that
    must name a moment. The validator reports neither a marker on something
    that is not a requirement nor a moment that does not exist."""
    faults = []
    marked = {}
    for kind, name, identifier, named in marks:
        if kind != "RequirementUsage":
            faults.append(f"{name}: marked, and not a requirement")
        if len(named) != 1 or not named <= set(MOMENTS):
            faults.append(f"{name}: names {sorted(named)}, not one moment")
        if identifier in marked:
            faults.append(f"{name} is marked twice")
        marked[identifier] = named
    faults += [
        f"{short} names no moment"
        for identifier, short in numbered.items()
        if identifier not in marked
    ]
    if set().union(*marked.values()) < set(MOMENTS):
        faults.append("a moment has no requirement")
    return faults


def marks_of(model):
    return [
        (owner["@type"], owner.get("declaredName"), owner["@id"], named)
        for owner, named in moments(model)
    ]


def numbered_requirements(model):
    """Every requirement of the model that is not a part of another: a part is
    verified with its requirement and carries no marker."""
    return {
        e["@id"]: name_of(e)
        for e in model.values()
        if is_requirement(model, e)
        and model[e["owner"]["@id"]]["@type"] != "RequirementUsage"
    }


def test_every_requirement_names_its_moment():
    model = export_model()
    numbered = numbered_requirements(model)
    assert numbered, "no requirement found"
    assert not moment_faults(marks_of(model), numbered)


def test_every_requirement_names_its_moment_detects_violation():
    model = export_model()
    marks = marks_of(model)
    numbered = numbered_requirements(model)
    kind, name, identifier, named = marks[0]

    assert moment_faults(marks[1:], numbered)
    assert moment_faults([*marks, marks[0]], numbered)
    assert moment_faults([("PartUsage", name, identifier, named), *marks[1:]], numbered)
    assert moment_faults([(kind, name, identifier, {"someday"}), *marks[1:]], numbered)
    assert moment_faults([(kind, name, identifier, set()), *marks[1:]], numbered)
    only = [mark for mark in marks if mark[3] == {"commit"}]
    assert moment_faults(only, {m[2]: m[1] for m in only})


SUFFIX = "_detects_violation"


def companion_faults(names):
    """A check has been seen failing: each test has a companion, and a
    companion has its test."""
    names = set(names)
    faults = [
        f"{name}: no companion shows it failing"
        for name in sorted(names)
        if not name.endswith(SUFFIX) and name + SUFFIX not in names
    ]
    return faults + [
        f"{name}: the companion of no test"
        for name in sorted(names)
        if name.endswith(SUFFIX) and name.removesuffix(SUFFIX) not in names
    ]


def written_tests():
    found = []
    for path in (ROOT / "tests").rglob("test_*.py"):
        tree = ast.parse(path.read_text())
        found += [
            node.name
            for node in ast.walk(tree)
            if isinstance(node, ast.FunctionDef) and node.name.startswith("test_")
        ]
    return found


def test_every_check_seen_failing():
    names = written_tests()
    assert names, "no test found"
    assert not companion_faults(names)


def test_every_check_seen_failing_detects_violation():
    names = written_tests()
    assert companion_faults([*names, "test_alone"])
    assert companion_faults([*names, "test_nothing" + SUFFIX])
