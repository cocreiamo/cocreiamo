"""The backward trace of the requirements (requirements/requirements-model.md, rule 11).

  trace_tool.py [--root DIR] [--model DIR] [--adr-dir DIR] [--strict]

`--model` is the directory of the model, relative to the root (default `requirements`); the
architecture repository passes `model`. `--adr-dir` is the directory of the ADRs of the
repository, relative to the root (default `docs/adr`).

Three checks, each a function of its inputs:
- every requirement names a source: a clause of a standard (its number, never its text; an
  annex clause is `A.2`), a stakeholder requirement, a decision of the founder or an ADR of
  the repository itself (its four-digit number, which must name a file of `docs/adr/` when
  that directory exists); the decision `unknown` is a warning, and a fault with --strict;
- every verification names a requirement of the model;
- every work record of type work-item names the requirements it satisfies, or says
  `satisfies: none` with a `satisfies-reason`.

A fourth check reads the attributes of a requirement (`@Characteristics`, rule 13 of the
specification): `rationale`, `type`, `priority` (only on a stakeholder requirement, the
files under `--stakeholder-dir`) and `risk` (the name of a file of `--risk-dir`, when that
directory exists). What is written is always checked; with `--require-attributes` every
requirement must also carry a rationale and a type. A repository opts in by passing that
flag to this task, and not before it has filled them.

Standard library only; the model is read through its JSON export.
"""

import argparse
import os
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "work")]

import work_tool
from sysml_reader import (
    characteristics,
    export_model,
    names_in_directory,
    requirement_docs,
    requirement_names,
    sources,
    verifications,
)

KINDS = ("clause", "stakeholder", "decision", "adr")
UNKNOWN = "unknown"
DECISION_ID = re.compile(r"^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$")
# A clause number: `5.2.5`, `5.2.5(b)`, the old `A2`, and an annex clause `A.2` or `A.2.1`.
CLAUSE_NUMBER = re.compile(
    r"^(([A-Za-z]\.?)?\d+(\.\d+)*(\([a-z0-9]+\))?"
    r"|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})$"
)
ADR_NUMBER = re.compile(r"^\d{4}$")
STAKEHOLDER_ID = re.compile(r"^[A-Za-z0-9]+([.-][A-Za-z0-9]+)*$")
FIELD_OF_KIND = {
    "clause": ("standard", "clause"),
    "stakeholder": ("stakeholder",),
    "decision": ("decision",),
    "adr": ("adr",),
}
TYPES = ("functional", "quality", "constraint", "interface")
PRIORITIES = ("essential", "important", "desirable")
RISK_ID = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
ALL_FIELDS = {"kind", "standard", "clause", "stakeholder", "decision", "adr"}


def source_faults(requirements, found, adrs=None):
    """(faults, warnings) of the sources: {requirement: [{field: value}]}. `adrs` is the
    set of the ADR numbers of the repository, or None when it keeps none to look in."""
    faults, warnings = [], []
    for requirement in sorted(requirements):
        held = found.get(requirement, [])
        if not held:
            faults.append(
                f"{requirement}: no source (kind clause, stakeholder or decision)"
            )
        for source in held:
            kind = source.get("kind")
            if kind not in KINDS:
                faults.append(
                    f"{requirement}: source kind {kind!r} is not one of {KINDS}"
                )
                continue
            needed = FIELD_OF_KIND[kind]
            extra = (
                {k for k, v in source.items() if v and k in ALL_FIELDS}
                - set(needed)
                - {"kind"}
            )
            faults += [
                f"{requirement}: a {kind} source sets {f}" for f in sorted(extra)
            ]
            faults += [
                f"{requirement}: a {kind} source has no {f}"
                for f in needed
                if not source.get(f)
            ]
            if (
                kind == "clause"
                and source.get("clause")
                and not CLAUSE_NUMBER.match(source["clause"])
            ):
                faults.append(
                    f"{requirement}: clause {source['clause']!r} is not a clause number (never the text of a clause)"
                )
            if (
                kind == "stakeholder"
                and source.get("stakeholder")
                and not STAKEHOLDER_ID.match(source["stakeholder"])
            ):
                faults.append(
                    f"{requirement}: stakeholder {source['stakeholder']!r} is not an id"
                )
            adr = source.get("adr")
            if kind == "adr" and adr and not ADR_NUMBER.match(adr):
                faults.append(
                    f"{requirement}: adr {adr!r} is not an ADR number (four digits)"
                )
            elif kind == "adr" and adr and adrs is not None and adr not in adrs:
                faults.append(
                    f"{requirement}: adr {adr} is not an ADR of this repository"
                )
            decision = source.get("decision")
            if kind == "decision" and decision == UNKNOWN:
                warnings.append(
                    f"{requirement}: source decision unknown, for the founder to resolve"
                )
            elif kind == "decision" and decision and not DECISION_ID.match(decision):
                faults.append(
                    f"{requirement}: decision {decision!r} is not a decision id (yyyy-mm-dd-slug)"
                )
    faults += [
        f"{r}: a source on something that is not a requirement"
        for r in sorted(set(found) - set(requirements))
    ]
    return faults, warnings


def attribute_faults(requirements, found, stakeholders, risks=None, required=False):
    """Faults of the attributes: {requirement: [{field: value}]} from `@Characteristics`.
    `stakeholders` is the set of the stakeholder requirements, `risks` the set of the risk
    records of the repository or None when it keeps none to look in; with `required`, a
    requirement lacks a rationale or a type is a fault."""
    faults = []
    for requirement in sorted(requirements):
        held = found.get(requirement, [])
        if len(held) > 1:
            faults.append(f"{requirement}: more than one @Characteristics")
        fields = held[0] if held else {}
        if required:
            faults += [
                f"{requirement}: no {name} (this repository requires the attributes)"
                for name in ("rationale", "type")
                if not fields.get(name)
            ]
        rationale = fields.get("rationale")
        if rationale is not None and len(rationale.split()) < 3:
            faults.append(f"{requirement}: the rationale is shorter than three words")
        kind = fields.get("type")
        if kind and kind not in TYPES:
            faults.append(f"{requirement}: type {kind!r} is not one of {TYPES}")
        priority = fields.get("priority")
        if priority and priority not in PRIORITIES:
            faults.append(
                f"{requirement}: priority {priority!r} is not one of {PRIORITIES}"
            )
        elif priority and requirement not in stakeholders:
            faults.append(
                f"{requirement}: only a stakeholder requirement has a priority"
            )
        risk = fields.get("risk")
        if risk and not RISK_ID.match(risk):
            faults.append(f"{requirement}: risk {risk!r} is not a risk record id")
        elif risk and risks is not None and risk not in risks:
            faults.append(
                f"{requirement}: risk {risk} is not a record of this repository"
            )
    faults += [
        f"{r}: attributes on something that is not a requirement"
        for r in sorted(set(found) - set(requirements))
    ]
    return faults


def risk_ids(root, risk_dir):
    """The ids of the risk records in `risk_dir` (files `<id>.md`, not README), or None
    when the directory does not exist."""
    folder = root / risk_dir
    if not folder.is_dir():
        return None
    return {p.stem for p in folder.glob("*.md") if p.is_file() and p.stem != "README"}


def adr_numbers(root, adr_dir):
    """The numbers of the ADRs in `adr_dir` (files `NNNN-slug.md`), or None when the
    directory does not exist: a repository with no ADRs cannot be asked about one."""
    folder = root / adr_dir
    if not folder.is_dir():
        return None
    return {p.name[:4] for p in folder.glob("[0-9][0-9][0-9][0-9]-*.md") if p.is_file()}


def verification_faults(found, names):
    """{verification: set of the requirements it verifies}: each verifies one, of the model."""
    faults = []
    for verification, targets in sorted(found.items()):
        if not targets:
            faults.append(f"{verification}: verifies no requirement")
        faults += [
            f"{verification}: verifies {t}, which is not a requirement"
            for t in sorted(targets)
            if t not in names
        ]
    return faults


def work_faults(records, names):
    """The work records [(stem, text)]: a work-item satisfies requirements of the model
    or says `satisfies: none` and why."""
    faults = []
    for stem, text in records:
        parsed = work_tool.parse(text)
        if parsed is None or parsed[0].get("type") != "work-item":
            continue
        fields = parsed[0]
        satisfies = fields.get("satisfies")
        if satisfies in (None, "", []):
            faults.append(
                f"{stem}.md: a work-item has no `satisfies` (requirements, or `none` with a reason)"
            )
        elif satisfies == "none":
            if not fields.get("satisfies-reason"):
                faults.append(
                    f"{stem}.md: `satisfies: none` needs a `satisfies-reason`"
                )
        elif not isinstance(satisfies, list):
            faults.append(f"{stem}.md: satisfies is a list of requirements or `none`")
        else:
            faults += [
                f"{stem}.md: satisfies {r}, which is not a requirement"
                for r in satisfies
                if r not in names
            ]
    return faults


def run(
    root,
    strict,
    model_dir="requirements",
    adr_dir="docs/adr",
    required=False,
    stakeholder_dir="model/stakeholder",
    risk_dir="risks",
):
    """Check the trace of the model in `model_dir` (relative to `root`)."""
    model = export_model(model_dir, root)
    names = requirement_names(model)
    ids = set(requirement_docs(model))
    faults, warnings = source_faults(ids, sources(model), adr_numbers(root, adr_dir))
    faults += verification_faults(verifications(model), names)
    faults += attribute_faults(
        ids,
        characteristics(model),
        names_in_directory(root, stakeholder_dir),
        risk_ids(root, risk_dir),
        required,
    )
    if (root / "work").is_dir():
        faults += work_faults(work_tool.read_records(root), names)
    if strict:
        faults, warnings = faults + warnings, []
    for line in warnings:
        print(f"requirements:trace: warning: {line}")
    for line in faults:
        print(f"requirements:trace: {line}", file=sys.stderr)
    return 1 if faults else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument(
        "--model",
        default="requirements",
        help="directory of the model, relative to the root",
    )
    parser.add_argument(
        "--adr-dir",
        default="docs/adr",
        help="directory of the ADRs of the repository, relative to the root",
    )
    parser.add_argument(
        "--require-attributes",
        action="store_true",
        help="every requirement must carry a rationale and a type (the repository opts in)",
    )
    parser.add_argument(
        "--stakeholder-dir",
        default="model/stakeholder",
        help="directory of the stakeholder requirements, relative to the root",
    )
    parser.add_argument(
        "--risk-dir",
        default="risks",
        help="directory of the risk records, relative to the root",
    )
    parser.add_argument(
        "--strict", action="store_true", help="an unknown source is a fault"
    )
    args = parser.parse_args()
    sys.exit(
        run(
            Path(args.root).resolve(),
            args.strict,
            args.model,
            args.adr_dir,
            args.require_attributes,
            args.stakeholder_dir,
            args.risk_dir,
        )
    )


if __name__ == "__main__":
    main()
