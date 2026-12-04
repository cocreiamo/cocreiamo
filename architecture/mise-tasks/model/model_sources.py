"""The backward trace of the requirements of model/, read from the JSON export of
the SysML v2 Pilot Implementation, never from the text of a file.

The sources, `@Applicability` (with `ApplicabilityKind`) and `@Example` are those of the organization's one library, shared/requirements/traceability.sysml,
and the shared check of them (requirements:trace, shared/mise-tasks/requirements/trace_tool.py)
judges their form. This file adds what is particular to this repository: a decision
source names a file of decisions/, a stakeholder source names a requirement of this
model, a clause source has an applicability with a rationale, and every requirement
is verified.
"""

import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SHARED = Path(os.environ.get("SHARED") or ROOT.parent / "shared")
sys.path.insert(0, str(SHARED / "mise-tasks" / "requirements"))

import sysml_reader as reader
import trace_tool

APPLICABILITIES = ("applies", "notApplicable")


def combined_model():
    """One file holding the trace library and every file of model/, the library and
    structure.sysml first: the pilot exports one file, and a package of one file is
    visible from the next."""
    files = sorted((ROOT / "model").rglob("*.sysml"))
    files.sort(key=lambda f: f.name != "structure.sysml")
    files.insert(0, SHARED / "requirements" / "traceability.sysml")
    target = ROOT / ".cache" / "model-all.sysml"
    target.parent.mkdir(exist_ok=True)
    target.write_text("\n".join(f.read_text() for f in files))
    return target


def marks(model, metadata):
    """{requirement identifier: fields} of every requirement marked with `@<metadata>`."""
    found = {}
    for usage in model.values():
        if (
            usage["@type"] == "MetadataUsage"
            and reader._type_name(model, usage) == metadata
        ):
            owner = model.get(usage["owner"]["@id"])
            if (
                owner
                and owner["@type"] == "RequirementUsage"
                and reader.identifier(owner)
            ):
                found[reader.identifier(owner)] = {
                    feature.get("declaredName"): value
                    for feature, value in _features(model, usage)
                }
    return found


def _features(model, usage):
    for feature in reader.children(model, usage, "FeatureMembership"):
        redefinition = next(reader.relationships(model, feature, "Redefinition"), None)
        redefined = (
            model.get(redefinition["redefinedFeature"]["@id"]) if redefinition else None
        )
        if redefined is not None:
            yield redefined, reader._feature_value(model, feature)


def source_faults(names, sources, applicabilities, verified_names, decision_ids):
    """What is wrong with the trace of `names`, one line each. Pure: it reads
    nothing but its arguments. `sources` is {name: [{field: value}]}."""
    faults, _ = trace_tool.source_faults(names, sources)
    for name in sorted(names):
        for source in sources.get(name, []):
            kind = source.get("kind")
            if kind == "decision" and source.get("decision") != trace_tool.UNKNOWN:
                if source.get("decision") not in decision_ids:
                    faults.append(
                        f"{name}: no file decisions/{source.get('decision')}.md"
                    )
            elif kind == "stakeholder" and source.get("stakeholder") not in names:
                faults.append(
                    f"{name}: no stakeholder requirement {source.get('stakeholder')!r}"
                )
            elif kind == "clause":
                applicability = applicabilities.get(name, {})
                if applicability.get("applicability") not in APPLICABILITIES:
                    faults.append(f"{name}: a clause source needs an applicability")
                elif not (applicability.get("rationale") or "").strip():
                    faults.append(f"{name}: an applicability needs a rationale")
        if name not in verified_names:
            faults.append(f"{name}: nothing verifies it")
    return faults


def model_faults():
    model = reader.export_model(combined_model(), SHARED)
    decision_ids = {p.stem for p in (ROOT / "decisions").glob("*.md")}
    names = set(reader.requirement_docs(model))
    verified = set().union(*reader.verifications(model).values())
    return source_faults(
        names,
        reader.sources(model),
        marks(model, "Applicability"),
        verified,
        decision_ids,
    ) + trace_tool.verification_faults(
        reader.verifications(model), reader.requirement_names(model)
    )


def matrix_text(sources, applicabilities, examples):
    """The compliance matrix as a markdown table per standard: one row per
    requirement that stands for a clause. A view, never edited by hand."""
    rows = {}
    for name, held in sources.items():
        for source in held:
            if source.get("kind") == "clause":
                rows.setdefault(source.get("standard"), []).append((name, source))
    lines = []
    for standard in sorted(rows):
        lines += [
            f"## {standard}",
            "",
            "| Clause | Applies? | Requirement | Example |",
            "| --- | --- | --- | --- |",
        ]
        for name, source in sorted(rows[standard], key=lambda r: r[1].get("clause")):
            applies = applicabilities.get(name, {}).get("applicability")
            example = "yes" if name in examples else ""
            lines.append(f"| {source.get('clause')} | {applies} | {name} | {example} |")
        lines.append("")
    return "\n".join(lines)


def main():
    if sys.argv[1:] == ["combine"]:
        print(combined_model())
        return 0
    if sys.argv[1:] == ["matrix"]:
        model = reader.export_model(combined_model(), SHARED)
        print(
            matrix_text(
                reader.sources(model),
                marks(model, "Applicability"),
                marks(model, "Example"),
            )
        )
        return 0
    faults = model_faults()
    for fault in faults:
        print(f"model:check: {fault}", file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
