"""Reading the requirements of requirements/ (one file each) through the JSON export of
the SysML v2 Pilot Implementation, never by parsing the text ourselves.
"""

import ast
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def export_model():
    """Elements of the model, by id: the target `model_export` of the BUILD.bazel of this folder."""
    subprocess.run(
        [
            "bazelisk",
            "build",
            "--noshow_progress",
            "--ui_event_filters=-info",
            "//infrastructure:model_export",
        ],
        cwd=ROOT,
        check=True,
        stdout=subprocess.DEVNULL,
    )
    path = ROOT.parent / "bazel-bin" / "infrastructure" / "model_export.json"
    exported = json.loads(path.read_text())
    elements = (e.get("payload", e) for e in exported)
    return {e["@id"]: e for e in elements}


def relationships(model, element, kind):
    for ref in element.get("ownedRelationship", []):
        relationship = model.get(ref["@id"])
        if relationship is not None and relationship["@type"] == kind:
            yield relationship


def children(model, element, kind=None):
    for ref in element.get("ownedRelationship", []):
        relationship = model.get(ref["@id"])
        if relationship is None or (kind and relationship["@type"] != kind):
            continue
        for child in relationship.get("ownedRelatedElement", []):
            if child["@id"] in model:
                yield model[child["@id"]]


def referenced(model, element):
    """The feature a `verify x` or `verify x.y` refers to, if any."""
    for subsetting in relationships(model, element, "ReferenceSubsetting"):
        target = model.get(subsetting["referencedFeature"]["@id"])
        if target is None:
            return None
        chain = list(relationships(model, target, "FeatureChaining"))
        if chain:  # `x.y`: the last feature of the chain
            return model.get(chain[-1]["chainingFeature"]["@id"])
        return target
    return None


def identifier(element):
    """How a requirement is addressed: its short name (the legacy R<n>) or its name."""
    return element.get("declaredShortName") or element.get("declaredName")


def is_requirement(model, element):
    return (
        element["@type"] == "RequirementUsage"
        and identifier(element)
        and referenced(model, element) is None
    )


def verifications(model):
    """The verification definitions of the model, by name, with what they verify."""
    found = {}
    for element in model.values():
        if element["@type"] != "VerificationCaseDefinition":
            continue
        targets = set()
        for objective in children(model, element, "ObjectiveMembership"):
            for verify in children(
                model, objective, "RequirementVerificationMembership"
            ):
                target = referenced(model, verify)
                if target is not None:
                    targets.add(target["@id"])
        found[element["declaredName"]] = targets
    return found


def names_of_tests(verifications=()):
    """Names of the written tests that implement a verification: those that
    carry the number of a requirement (test_R..., the form no longer accepted
    for a new test) and those named exactly like one of `verifications`.

    A test is a Python function under tests/, or a run of the tests of a unit
    (`run "test_R..."` in a *.tftest.hcl file).
    """
    names = set()
    for path in (ROOT / "tests").rglob("test_*.py"):
        tree = ast.parse(path.read_text())
        names |= {
            node.name
            for node in ast.walk(tree)
            if isinstance(node, ast.FunctionDef)
            and (node.name.startswith("test_R") or node.name in verifications)
        }
    for path in unit_test_files():
        runs = re.findall(r'^run "(test_\w+)"', path.read_text(), re.MULTILINE)
        names |= {r for r in runs if r.startswith("test_R") or r in verifications}
    return names


def unit_test_files():
    """The test files of the units, wherever they are, outside the cache."""
    return sorted(
        p
        for p in ROOT.rglob("*.tftest.hcl")
        if ".cache" not in p.relative_to(ROOT).parts
    )


MOMENTS = ("commit", "review", "promotion", "runtime")


def moments(model):
    """For each marker of the model: the element it sits on and the moments it names."""
    values = {
        e["@id"]: e.get("declaredName")
        for e in model.values()
        if e["@type"] == "EnumerationUsage"
    }

    def named(element, seen):
        found = set()
        for key, value in element.items():
            for item in value if isinstance(value, list) else [value]:
                if not isinstance(item, dict) or "@id" not in item:
                    continue
                identifier = item["@id"]
                if identifier in values:
                    found.add(values[identifier])
                elif (
                    key in ("ownedRelationship", "ownedRelatedElement")
                    and identifier in model
                    and identifier not in seen
                ):
                    seen.add(identifier)
                    found |= named(model[identifier], seen)
        return found

    def marker(element):
        typing = next(relationships(model, element, "FeatureTyping"), None)
        target = model.get(typing["type"]["@id"]) if typing else None
        return target is not None and target.get("declaredName") == "FitnessFunction"

    # Only the marker of a fitness function: a `@Source` names an enumeration too.
    for element in model.values():
        if element["@type"] == "MetadataUsage" and marker(element):
            yield model[element["owner"]["@id"]], named(element, set())
