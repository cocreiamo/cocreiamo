"""Reading a requirements model through the JSON export of the SysML v2 Pilot
Implementation, never by parsing the text ourselves.

The one reader of the organization: the tests of this repository and the task
`requirements:trace` use it, and a product reaches it through its `shared/` pointer.
Standard library only.
"""

import fcntl
import functools
import hashlib
import json
import os
import shutil
import subprocess
from pathlib import Path


def monorepo_root(folder):
    """The directory with MODULE.bazel that holds `folder`."""
    for candidate in (folder, *folder.parents):
        if (candidate / "MODULE.bazel").is_file():
            return candidate
    raise FileNotFoundError(f"no MODULE.bazel above {folder}")


def _bazel(repository, *arguments):
    return subprocess.run(
        ["bazelisk", *arguments],
        cwd=repository,
        check=True,
        capture_output=True,
        text=True,
    ).stdout


def _export_key(repository, directory):
    """A digest of every input of an export: the names and content of the files, the pinned
    pilot, and the two sources of the tool that runs it."""
    digest = hashlib.sha256(os.environ.get("SYSML_PILOT_SHA256", "").encode())
    for name in ("sysml_export.py", "sysml_pilot.py"):
        digest.update((repository / "shared" / "bazel" / name).read_bytes())
    for file in sorted(directory.rglob("*.sysml")):
        digest.update(str(file.relative_to(directory)).encode() + b"\0")
        digest.update(file.read_bytes() + b"\0")
    return digest.hexdigest()


def _export_directory(repository, directory):
    """The export of a directory of SysML files outside any folder's target, by the same tools.
    The pilot takes about half a minute a run, so the export is kept under `.cache/` by the
    digest of its inputs (`_export_key`): a directory with the content of one already exported,
    by this process or another worker, is not exported again. A lock per key makes a second
    caller of the same content wait for the first instead of running the pilot again."""
    folder = repository / ".cache" / "model-exports"
    folder.mkdir(parents=True, exist_ok=True)
    key = _export_key(repository, directory)
    done = folder / f"{key}.json"
    with open(folder / f"{key}.lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if not done.is_file():
            produced = _export_directory_uncached(repository, directory)
            staging = done.with_suffix(f".{os.getpid()}.tmp")
            shutil.copyfile(produced, staging)
            staging.replace(done)
    return done


@functools.cache
def _pilot_tools(repository):
    """The exporter tool, the pilot's exporter and its library, built once per process: each
    bazelisk call waits for every other command on the Bazel server of the checkout."""
    labels = (
        "//shared/bazel:sysml_export",
        "@sysml_pilot//:to_json",
        "@sysml_pilot//:library.tar",
    )
    quiet = ["--noshow_progress", "--ui_event_filters=-info"]
    _bazel(repository, "build", *quiet, labels[0], labels[1])
    pilot = "external/+http_archive+sysml_pilot"
    tool = repository / "bazel-bin" / "shared" / "bazel" / "sysml_export"
    exporter = repository / "bazel-bin" / pilot / "to_json"
    library = (
        Path(_bazel(repository, "info", "output_base").strip()) / pilot / "library.tar"
    )
    return tool, exporter, library


def _export_directory_uncached(repository, directory):
    tool, exporter, library = _pilot_tools(repository)
    files = [
        f"{file}={file.relative_to(directory)}"
        for file in sorted(directory.rglob("*.sysml"))
    ]
    out = directory.parent / f"{directory.name}-export.json"
    subprocess.run(
        [tool, "--exporter", exporter, "--library", library, "--out", out, *files],
        check=True,
    )
    return out


def export_model(source=None, root=None, build=True, exported=None):
    """Elements of the model of a folder, by id: the JSON that Bazel builds as the target
    `model_export` of the folder's BUILD.bazel, which caches it by the content of the model's
    files. `root` is the folder (default: the working directory). A `source` that is a
    directory outside `root` (a fixture of a test) is exported by the same tools instead.
    `build=False` reads the export a caller has just built with the folder's other targets.
    `exported` is the path of an export already built (a test under Bazel receives it as data):
    it is read as it is and no Bazel command runs."""
    if exported is not None:
        return _elements(Path(exported))
    root = Path(root or os.environ.get("MISE_PROJECT_ROOT") or Path.cwd()).resolve()
    repository = monorepo_root(root)
    package = root.relative_to(repository).as_posix()
    outside = (
        source is not None
        and Path(source).is_absolute()
        and not Path(source).resolve().is_relative_to(root)
    )
    if outside:
        path = _export_directory(repository, Path(source))
        exported = json.loads(path.read_text())
        elements = (e.get("payload", e) for e in exported)
        return {e["@id"]: e for e in elements}
    target = f"//{'' if package == '.' else package}:model_export"
    if build:
        subprocess.run(
            [
                "bazelisk",
                "build",
                "--noshow_progress",
                "--ui_event_filters=-info",
                target,
            ],
            cwd=repository,
            check=True,
            stdout=subprocess.DEVNULL,
        )
    name = "model_export.json"
    path = repository / "bazel-bin" / ("" if package == "." else package) / name
    return _elements(path)


def _elements(path):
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
    """The feature a `verify x` refers to, if any."""
    for subsetting in relationships(model, element, "ReferenceSubsetting"):
        return model.get(subsetting["referencedFeature"]["@id"])
    return None


def identifier(element):
    """How a requirement is addressed: its short name (R1, R2, ..., the legacy
    form) or, when it has none, its name, which is its identifier."""
    return element.get("declaredShortName") or element.get("declaredName")


def is_requirement(model, element):
    return (
        element["@type"] == "RequirementUsage"
        and identifier(element)
        and referenced(model, element) is None
    )


def requirement_docs(model):
    """The `doc` text of every requirement, by identifier."""
    docs = {}
    for element in model.values():
        if is_requirement(model, element):
            docs[identifier(element)] = " ".join(
                child["body"].strip()
                for child in children(model, element)
                if child["@type"] == "Documentation"
            )
    return docs


def verifications(model):
    """{verification name: set of short names of the requirements it verifies}."""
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
                    targets.add(identifier(target))
        found[element["declaredName"]] = targets
    return found


# ---- Fitness functions: requirements marked in the model ---------------------


def _type_name(model, element):
    typing = next(relationships(model, element, "FeatureTyping"), None)
    target = model.get(typing["type"]["@id"]) if typing else None
    return target.get("declaredName") if target else None


def _bound_value(model, feature):
    return next(children(model, feature, "FeatureValue"), None)


def fitness_functions(model, metadata="FitnessFunction"):
    """{requirement short name: trigger} for every requirement marked with
    `@FitnessFunction { trigger = Trigger::commit; }`. The trigger is the name of
    the enumeration value, or None when the marker sets none: the pilot does not
    report a missing trigger, so a test does."""
    found = {}
    for usage in model.values():
        if usage["@type"] != "MetadataUsage" or _type_name(model, usage) != metadata:
            continue
        target = model.get(usage["owner"]["@id"])
        trigger = None
        for feature in children(model, usage, "FeatureMembership"):
            redefinition = next(relationships(model, feature, "Redefinition"), None)
            redefined = (
                model.get(redefinition["redefinedFeature"]["@id"])
                if redefinition
                else None
            )
            if redefined is None or redefined.get("declaredName") != "trigger":
                continue
            reference = _bound_value(model, feature)
            membership = (
                next(relationships(model, reference, "Membership"), None)
                if reference
                else None
            )
            value = (
                model.get(membership["memberElement"]["@id"]) if membership else None
            )
            trigger = value.get("declaredName") if value else None
        if target and target["@type"] == "RequirementUsage" and identifier(target):
            found[identifier(target)] = trigger
    return found


def enumeration_values(model, name):
    """The names of the values of the enumeration definition `name`."""
    found = None
    for element in model.values():
        if element["@type"] == "EnumerationDefinition" and (
            element.get("declaredName") == name
        ):
            found = {c.get("declaredName") for c in children(model, element)}
    return found


# ---- Thresholds: numbers held in the model --------------------------------------
# Promoted from a spike with the Pilot Implementation: a threshold is an attribute
# of a requirement bound to a literal with a unit, e.g.
# `attribute maxStartTime : ISQ::DurationValue = 180 [SI::s];`.

LITERALS = {"LiteralInteger", "LiteralRational"}


def _quantity(model, expression):
    """(value, unit) of a literal `180` or `180 [s]`; None for anything else.

    `180 [s]` is an OperatorExpression with operator "[" whose two parameters
    are bound to the literal and to a reference whose Membership points at the
    unit, exported as a library stub with declaredShortName "s".
    """
    if expression is None:
        return None
    if expression["@type"] in LITERALS:
        return (expression["value"], None)
    if (
        expression["@type"] == "OperatorExpression"
        and expression.get("operator") == "["
    ):
        number, unit = (
            _bound_value(model, p)
            for p in children(model, expression, "ParameterMembership")
        )
        if number is None or number["@type"] not in LITERALS or unit is None:
            return None
        membership = next(relationships(model, unit, "Membership"), None)
        target = model.get(membership["memberElement"]["@id"]) if membership else None
        if target is None:
            return None
        return (
            number["value"],
            target.get("declaredShortName") or target.get("declaredName"),
        )
    return None


def thresholds(model):
    """{requirement short name: {threshold name: (value, unit)}}: the attributes
    of a requirement that are bound to a literal, with or without a unit. The
    pilot does not check that the unit fits the attribute's quantity, so a test
    that reads a threshold also asserts its unit."""
    found = {}
    for requirement in model.values():
        if requirement["@type"] != "RequirementUsage" or not identifier(requirement):
            continue
        values = {}
        for attribute in children(model, requirement, "FeatureMembership"):
            if attribute["@type"] == "AttributeUsage":
                quantity = _quantity(model, _bound_value(model, attribute))
                if quantity is not None:
                    values[attribute.get("declaredName")] = quantity
        if values:
            found[identifier(requirement)] = values
    return found


# ---- Sources: the backward trace of a requirement ---------------------------------
# `@Source { kind = SourceKind::decision; decision = "<id>"; }` of
# requirements/traceability.sysml, the one definition of every repository.


def _feature_value(model, feature):
    """The text of a literal string or the name of an enumeration value, or None."""
    value = _bound_value(model, feature)
    if value is None:
        return None
    if value["@type"] == "LiteralString":
        return value["value"]
    membership = next(relationships(model, value, "Membership"), None)
    target = model.get(membership["memberElement"]["@id"]) if membership else None
    return target.get("declaredName") if target else None


def metadata_fields(model, metadata, kind="RequirementUsage"):
    """{identifier: [{field: value}]}: one dictionary for every `@<metadata>` of an element
    of the type `kind` (a requirement by default), with the fields it sets, read as text or as
    the name of an enumeration value. An element with none is absent."""
    found = {}
    for usage in model.values():
        if usage["@type"] != "MetadataUsage" or _type_name(model, usage) != metadata:
            continue
        target = model.get(usage["owner"]["@id"])
        if not (target and target["@type"] == kind and identifier(target)):
            continue
        fields = {}
        for feature in children(model, usage, "FeatureMembership"):
            redefinition = next(relationships(model, feature, "Redefinition"), None)
            redefined = (
                model.get(redefinition["redefinedFeature"]["@id"])
                if redefinition
                else None
            )
            if redefined is not None:
                fields[redefined.get("declaredName")] = _feature_value(model, feature)
        found.setdefault(identifier(target), []).append(fields)
    return found


def sources(model, metadata="Source"):
    """The `@Source` markers of the requirements (fields kind, standard, clause,
    stakeholder, decision, adr)."""
    return metadata_fields(model, metadata)


def characteristics(model):
    """The `@Characteristics` markers of the requirements (fields rationale, type,
    priority, risk): {requirement identifier: [{field: value}]}."""
    return metadata_fields(model, "Characteristics")


def kebab_to_camel(stem):
    """`every-requirement-has-source` is the file of `everyRequirementHasSource`."""
    first, *rest = stem.split("-")
    return first + "".join(word.capitalize() for word in rest)


def names_in_directory(root, directory):
    """The requirement names of the files `<kebab-name>.sysml` under `directory`
    (relative to `root`); empty when the directory does not exist."""
    folder = Path(root) / directory
    if not folder.is_dir():
        return set()
    return {kebab_to_camel(p.stem) for p in folder.rglob("*.sysml")}


def requirement_names(model):
    """Every name a requirement is addressed by: its name and its short name (the
    legacy alias), when it has one."""
    return {
        name
        for element in model.values()
        if is_requirement(model, element)
        for name in (element.get("declaredName"), element.get("declaredShortName"))
        if name
    }


# ---- Concerns, framing, assumptions and verification methods (rules 16 to 21) ------


def concerns(model):
    """{concern name: {"doc": text, "stakeholders": [type names]}}: the concerns declared
    in a package, as `concern <name> { ... stakeholder <s> : <Type>; }`. A concern a
    requirement declares inside itself (`frame concern x;`) is not one of these."""
    found = {}
    for element in model.values():
        if element["@type"] != "ConcernUsage" or not element.get("declaredName"):
            continue
        owner = model.get(element["owner"]["@id"]) if "owner" in element else None
        if owner is None or owner["@type"] != "Package":
            continue
        stakeholders = []
        for membership in relationships(model, element, "StakeholderMembership"):
            member = model.get(membership["memberElement"]["@id"])
            stakeholders.append(_type_name(model, member) if member else None)
        found[element["declaredName"]] = {
            "doc": " ".join(
                c["body"].strip()
                for c in children(model, element)
                if c["@type"] == "Documentation"
            ),
            "stakeholders": stakeholders,
        }
    return found


def framed_concerns(model):
    """{requirement identifier: [concern name or None]}: what each `frame <concern>;` of a
    requirement refers to. None is a framing that refers to no declared concern: the form
    `frame concern x;` declares a new one instead of naming a concern of the model."""
    declared = concerns(model)
    found = {}
    for requirement in model.values():
        if not is_requirement(model, requirement):
            continue
        names = []
        for membership in relationships(model, requirement, "FramedConcernMembership"):
            usage = model.get(membership["memberElement"]["@id"])
            reference = next(relationships(model, usage, "ReferenceSubsetting"), None)
            target = (
                model.get(reference["referencedFeature"]["@id"]) if reference else None
            )
            name = target.get("declaredName") if target else None
            names.append(name if name in declared else None)
        found[identifier(requirement)] = names
    return found


def assumptions(model):
    """{requirement identifier: [{"name": declared name or None, "doc": text}]}: every
    `assume constraint` of a requirement."""
    found = {}
    for requirement in model.values():
        if not is_requirement(model, requirement):
            continue
        held = []
        for membership in relationships(
            model, requirement, "RequirementConstraintMembership"
        ):
            if membership.get("kind") != "assumption":
                continue
            constraint = model.get(membership["memberElement"]["@id"])
            held.append(
                {
                    "name": membership.get("memberName")
                    or constraint.get("declaredName"),
                    "doc": " ".join(
                        c["body"].strip()
                        for c in children(model, constraint)
                        if c["@type"] == "Documentation"
                    ),
                }
            )
        found[identifier(requirement)] = held
    return found


def verification_methods(model):
    """{verification name: method}: the `@VerifiedBy { method = ...; }` of each verification;
    a verification with none is verified by test, the method of the others of the model."""
    marked = metadata_fields(model, "VerifiedBy", "VerificationCaseDefinition")
    return {
        name: (marked.get(name) or [{}])[0].get("method") or "test"
        for name in verifications(model)
    }
