"""A view of the requirements of a repository (requirements/requirements-model.md, rule 15).

  view_tool.py [--root DIR] [--model DIR] [--item syrs|strs] [--stakeholder-dir DIR]
               [--title TEXT] [--output FILE]

Renders the requirements of the model into one Markdown document, grouped by type
(functional, quality, constraint, interface, and those with no type), each with its
statement, rationale, sources, verifications, priority and risk. `--item strs` keeps the
stakeholder requirements (the files under `--stakeholder-dir`), `--item syrs` (the
default) the others. The view is generated from the model and never edited; it is written
to `.cache/views/<item>.md` unless `--output` says otherwise, and a repository commits it
only if it wants it.

Standard library only; the model is read through its JSON export.
"""

import argparse
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]

from language_tool import normalise
from sysml_reader import (
    characteristics,
    export_model,
    names_in_directory,
    requirement_docs,
    sources,
    verifications,
)

GROUPS = (
    ("functional", "Functional requirements"),
    ("quality", "Quality requirements"),
    ("constraint", "Constraints"),
    ("interface", "Interface requirements"),
    (None, "Requirements with no type"),
)
ITEMS = {
    "syrs": "System requirements specification (view)",
    "strs": "Stakeholder requirements specification (view)",
}


def describe_source(source):
    kind = source.get("kind")
    if kind == "clause":
        return f"{source.get('standard')} clause {source.get('clause')}"
    return f"{kind} {source.get(kind)}"


def render(title, docs, found_sources, found_attributes, found_verifications):
    """The Markdown of {requirement: statement} with its sources, attributes and the
    verifications {name: set of requirements}. A function of its inputs."""
    verified_by = {}
    for verification, targets in found_verifications.items():
        for target in targets:
            verified_by.setdefault(target, []).append(verification)
    lines = [
        f"# {title}",
        "",
        f"Generated from the requirements model; do not edit. Requirements: {len(docs)}.",
        "",
    ]
    for kind, heading in GROUPS:
        members = sorted(
            r for r in docs if (found_attributes.get(r) or [{}])[0].get("type") == kind
        )
        if not members:
            continue
        lines += [f"## {heading}", ""]
        for requirement in members:
            fields = (found_attributes.get(requirement) or [{}])[0]
            lines += [
                f"### {requirement}",
                "",
                normalise(docs[requirement]) or "(no statement)",
                "",
            ]
            rows = [
                ("Rationale", fields.get("rationale")),
                (
                    "Sources",
                    "; ".join(
                        describe_source(s) for s in found_sources.get(requirement, [])
                    ),
                ),
                ("Verified by", ", ".join(sorted(verified_by.get(requirement, [])))),
                ("Priority", fields.get("priority")),
                ("Risk", fields.get("risk")),
            ]
            lines += [f"- {name}: {value}" for name, value in rows if value] + [""]
    return "\n".join(lines).rstrip() + "\n"


def select(docs, stakeholders, item):
    """The requirements of the item: the stakeholder ones, or the others."""
    wanted = item == "strs"
    return {r: d for r, d in docs.items() if (r in stakeholders) == wanted}


def run(root, model_dir, item, stakeholder_dir, title, output):
    model = export_model(model_dir, root)
    docs = select(
        requirement_docs(model), names_in_directory(root, stakeholder_dir), item
    )
    text = render(
        title or ITEMS[item],
        docs,
        sources(model),
        characteristics(model),
        verifications(model),
    )
    path = Path(output) if output else root / ".cache" / "views" / f"{item}.md"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)
    print(f"requirements:view: wrote {path} ({len(docs)} requirements)")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--model", default="requirements")
    parser.add_argument("--item", choices=sorted(ITEMS), default="syrs")
    parser.add_argument("--stakeholder-dir", default="model/stakeholder")
    parser.add_argument("--title", default=None)
    parser.add_argument("--output", default=None)
    args = parser.parse_args()
    sys.exit(
        run(
            Path(args.root).resolve(),
            args.model,
            args.item,
            args.stakeholder_dir,
            args.title,
            args.output,
        )
    )


if __name__ == "__main__":
    main()
