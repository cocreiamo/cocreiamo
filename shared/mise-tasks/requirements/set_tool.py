"""The checks of the requirements as a set (requirements/requirements-model.md, rules 16 to 21).

  set_tool.py check    [--root DIR] [--model DIR] [--decision-dir DIR] [--base REF]
  set_tool.py generate [--root DIR] [--model DIR] [--decision ID]

`check` reads the model through its JSON export and reports, each check a function of its inputs:
- concerns: every concern names a stakeholder and is framed by a requirement (completeness);
  a requirement frames a concern of the model; a requirement that frames none is listed in
  `unframed.toml`, a list that only shrinks;
- assumptions: an `assume constraint` is a statement of at least three words and holds no
  "shall" (it is a condition, not a requirement);
- verification methods: a verification that is not a test has a record in `records/`, or is
  listed in `inspections-pending.toml` (inspections not yet done; a list that only shrinks);
- the set: no two requirements state the same, and no two set different values of one threshold;
- the baseline: a requirement with the status baselined matches its digest in `baseline.toml`,
  and the file changes only in a change that carries a decision of the founder.

`generate` writes `unframed.toml` and `inspections-pending.toml` (they can only remove names)
and `baseline.toml` (a new or changed entry needs `--decision`, the id of the founder's
decision record).

`--base` is the git revision the change started from (default: the merge base with
`origin/main`, or the environment variable REQUIREMENTS_BASE_REF); without a base the two
checks that compare with it are skipped and say so.

Standard library only.
"""

import argparse
import datetime
import difflib
import hashlib
import json
import os
import re
import subprocess
import sys
import tomllib
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]

from sysml_reader import (
    assumptions,
    characteristics,
    concerns,
    export_model,
    framed_concerns,
    requirement_docs,
    sources,
    thresholds,
    verification_methods,
    verifications,
)

METHODS = ("test", "inspection", "analysis", "demonstration")
DECISION_ID = re.compile(r"^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$")
MIN_WORDS = 3
# The threshold maxStatementSimilarityPercent of requirements/no-two-requirements-state-the-same.sysml.
SAME_PERCENT = 92
UNFRAMED_FILE = "unframed.toml"
BASELINE_FILE = "baseline.toml"
INSPECTIONS_FILE = "inspections-pending.toml"
RECORD_FIELDS = ("requirement", "method", "date", "result", "holds")


# ---- Concerns (rule 16) ----------------------------------------------------------------


def concern_faults(declared, framed):
    """Completeness: `declared` is {concern: {doc, stakeholders}}, `framed` {requirement:
    [concern or None]}. A concern names a stakeholder and says what it wants, and at least one
    requirement frames it."""
    faults = []
    used = {c for names in framed.values() for c in names if c}
    for name, concern in sorted(declared.items()):
        if not [s for s in concern["stakeholders"] if s]:
            faults.append(
                f"concern {name}: no stakeholder (`stakeholder <name> : <Type>;`)"
            )
        if len(concern["doc"].split()) < MIN_WORDS:
            faults.append(f"concern {name}: its words are shorter than three")
        if name not in used:
            faults.append(
                f"concern {name}: no requirement frames it (`frame <Package>::{name};`)"
            )
    return faults


def framing_faults(requirements, framed, unframed):
    """A requirement frames a concern of the model, or is listed in `unframed` (the ones
    that existed before this rule, which only shrinks)."""
    faults = []
    for requirement in sorted(requirements):
        names = framed.get(requirement, [])
        if None in names:
            faults.append(
                f"{requirement}: a frame refers to no concern of the model "
                "(`frame <Package>::<concern>;`, not `frame concern <name>;`, which declares a new one)"
            )
        if any(names):
            if requirement in unframed:
                faults.append(
                    f"{requirement}: frames a concern and is still in {UNFRAMED_FILE}: "
                    "run `mise run requirements:generate-lists`"
                )
        elif requirement not in unframed:
            faults.append(
                f"{requirement}: frames no concern: a requirement frames at least one "
                "concern (`frame <Package>::<concern>;`); only the requirements listed in "
                f"{UNFRAMED_FILE} are exempt, and no name is added to it"
            )
    faults += [
        f"{name}: listed in {UNFRAMED_FILE} but is not a requirement"
        for name in sorted(set(unframed) - set(requirements))
    ]
    return faults


def growth_faults(before, after, label):
    """A list that only shrinks: the names of `after` that `before` did not hold. `before`
    is None when there is no earlier list to compare with."""
    if before is None:
        return []
    return [
        f"{name}: added to {label}, which only shrinks"
        for name in sorted(set(after) - set(before))
    ]


def next_unframed(requirements, framed, previous):
    """The list to write: the requirements that frame nothing, and, once a list exists, only
    those it already held."""
    unframed = {r for r in requirements if not any(framed.get(r, []))}
    return sorted(unframed if previous is None else unframed & set(previous))


# ---- Assumptions (rule 17) --------------------------------------------------------------


def assumption_faults(found):
    """{requirement: [{name, doc}]}: an assumption is prose of at least three words that holds
    no "shall", and the names of the assumptions of one requirement differ."""
    faults = []
    for requirement, held in sorted(found.items()):
        names = [a["name"] for a in held if a["name"]]
        faults += [
            f"{requirement}: two assumptions are named {n}"
            for n in sorted({n for n in names if names.count(n) > 1})
        ]
        for number, assumption in enumerate(held, 1):
            label = assumption["name"] or f"number {number}"
            words = assumption["doc"].split()
            if len(words) < MIN_WORDS:
                faults.append(
                    f"{requirement}: assumption {label} is not a statement of three words"
                )
            if re.search(r"\bshall\b", assumption["doc"], re.IGNORECASE):
                faults.append(
                    f"{requirement}: assumption {label} says shall: a condition is stated "
                    "as what is taken to be true, and what must happen is a requirement"
                )
    return faults


# ---- Verification methods (rule 20) -----------------------------------------------------


def front_matter(text):
    """{key: value} of the flat `key: value` lines between the two `---` lines of a record,
    or None when the text has none."""
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None
    fields = {}
    for line in lines[1:]:
        if line.strip() == "---":
            return fields
        key, separator, value = line.partition(":")
        if separator:
            fields[key.strip()] = value.strip().strip('"')
    return None


def record_faults(name, method, requirements, text, today):
    """The record of a verification that is not a test: front matter with the requirement it
    verifies, its method, the date, the result `pass` and what it holds."""
    if text is None:
        return [
            f"{name}: no record records/{name}.md (a {method} holds its result there)"
        ]
    fields = front_matter(text)
    if fields is None:
        return [f"{name}: the record has no front matter between two --- lines"]
    faults = [
        f"{name}: the record has no {key}"
        for key in RECORD_FIELDS
        if not fields.get(key)
    ]
    if fields.get("requirement") and fields["requirement"] not in requirements:
        faults.append(
            f"{name}: the record is about {fields['requirement']}, "
            f"which the verification does not verify"
        )
    if fields.get("method") and fields["method"] != method:
        faults.append(
            f"{name}: the record says {fields['method']}, the verification {method}"
        )
    if fields.get("result") and fields["result"] != "pass":
        faults.append(
            f"{name}: the result of the record is {fields['result']}, not pass"
        )
    if fields.get("date"):
        try:
            when = datetime.date.fromisoformat(fields["date"])
        except ValueError:
            faults.append(f"{name}: the date {fields['date']!r} is not yyyy-mm-dd")
        else:
            if when > today:
                faults.append(f"{name}: the date {fields['date']} is in the future")
    if fields.get("holds") and len(fields["holds"].split()) < MIN_WORDS:
        faults.append(f"{name}: `holds` is shorter than three words")
    return faults


def method_faults(methods, found, records, today, pending=()):
    """`methods` {verification: method}, `found` {verification: requirements it verifies},
    `records` {verification: text of its record}, `pending` the names of the inspections not
    yet done. A test is named test_...; any other method is named <method>_... and has a
    record, or is listed as pending until its first real act; a record is of a verification."""
    faults = []
    for name, method in sorted(methods.items()):
        if method not in METHODS:
            faults.append(f"{name}: method {method!r} is not one of {METHODS}")
            continue
        if not name.startswith(f"{method}_"):
            faults.append(
                f"{name}: a verification by {method} is named {method}_<what>"
            )
        if method == "test":
            if name in records:
                faults.append(f"{name}: a test has no record, only its test")
            if name in pending:
                faults.append(f"{name}: a test is no inspection to do")
            continue
        if name in pending:
            if name in records:
                faults.append(
                    f"{name}: has a record and is still in {INSPECTIONS_FILE}: "
                    "run `mise run requirements:generate-lists`"
                )
            continue
        faults += record_faults(
            name, method, found.get(name, set()), records.get(name), today
        )
    faults += [
        f"{name}: listed in {INSPECTIONS_FILE} but is no verification"
        for name in sorted(set(pending) - set(methods))
    ]
    faults += [
        f"records/{name}.md: no verification of that name"
        for name in sorted(set(records) - set(methods))
    ]
    return faults


def next_inspections(methods, records, previous):
    """The list to write: the verifications that are no test and have no record, and, once
    a list exists, only those it already held."""
    todo = {n for n, m in methods.items() if m != "test" and n not in records}
    return sorted(todo if previous is None else todo & set(previous))


def read_records(folder):
    """{verification name: text} of the files `<name>.md` of a folder (README excluded)."""
    if not folder.is_dir():
        return {}
    return {
        p.stem: p.read_text() for p in sorted(folder.glob("*.md")) if p.stem != "README"
    }


# ---- The set (rule 21) ------------------------------------------------------------------


def normalised(text):
    """A statement without case, punctuation and the shape of its lines."""
    return " ".join(re.sub(r"[^a-z0-9 ]", " ", text.lower()).split())


def duplicate_faults(docs):
    """Two requirements that state the same: the same normalised words, or a similarity of
    the two texts above SAME_PERCENT."""
    faults = []
    texts = {name: normalised(doc) for name, doc in docs.items()}
    names = sorted(texts)
    for number, first in enumerate(names):
        for second in names[number + 1 :]:
            a, b = texts[first], texts[second]
            matcher = difflib.SequenceMatcher(None, a, b)
            limit = SAME_PERCENT / 100
            if a == b or (matcher.quick_ratio() > limit and matcher.ratio() > limit):
                faults.append(f"{first} and {second} state the same")
    return faults


def threshold_faults(found):
    """{requirement: {threshold: (value, unit)}}: a threshold of one name has one value and
    one unit wherever it is set, and a `min<X>` never exceeds a `max<X>` of the same unit."""
    faults = []
    held = {}
    for requirement, values in sorted(found.items()):
        for name, quantity in sorted(values.items()):
            held.setdefault(name, []).append((requirement, quantity))
    for name, sets in sorted(held.items()):
        if len({q for _, q in sets}) > 1:
            where = ", ".join(f"{r} = {q[0]} {q[1] or ''}".rstrip() for r, q in sets)
            faults.append(f"{name} is set to different values: {where}")
    for name, sets in sorted(held.items()):
        if not name.startswith("min"):
            continue
        for requirement, (low, unit) in sets:
            for other, (high, high_unit) in held.get("max" + name[3:], []):
                if unit == high_unit and _number(low) > _number(high):
                    faults.append(
                        f"{name} ({requirement}) is above {'max' + name[3:]} ({other})"
                    )
    return faults


def _number(value):
    return float(value)


# ---- The baseline (rules 18 and 19) -----------------------------------------------------


def requirement_digest(
    name, docs, found_thresholds, held_assumptions, framed, held_sources, fields
):
    """The digest of what a requirement says: its statement, thresholds, assumptions, framed
    concerns, sources and attributes, never its status."""
    content = {
        "statement": " ".join(docs[name].split()),
        "thresholds": {
            k: [v[0], v[1]] for k, v in sorted(found_thresholds.get(name, {}).items())
        },
        "assumptions": sorted(a["doc"] for a in held_assumptions.get(name, [])),
        "frames": sorted(c or "" for c in framed.get(name, [])),
        "sources": sorted(
            json.dumps(s, sort_keys=True) for s in held_sources.get(name, [])
        ),
        "attributes": sorted(
            json.dumps({k: v for k, v in f.items() if k != "status"}, sort_keys=True)
            for f in fields.get(name, [])
        ),
    }
    return hashlib.sha256(
        json.dumps(content, sort_keys=True, ensure_ascii=True).encode()
    ).hexdigest()


def statuses(found):
    """{requirement: status}; no status is proposed."""
    return {
        name: (held[0].get("status") if held else None) or "proposed"
        for name, held in found.items()
    }


def baseline_faults(status, digests, entries, decisions):
    """`status` {requirement: status}, `digests` {requirement: digest now}, `entries`
    {requirement: {digest, decision}} of baseline.toml, `decisions` the ids of the decision
    records of the founder (None when there is no directory to look in). The entries are
    exactly the baselined requirements, each with the digest of its text now."""
    faults = []
    baselined = {n for n, s in status.items() if s == "baselined"}
    for name in sorted(baselined):
        entry = entries.get(name)
        if entry is None:
            faults.append(
                f"{name}: baselined but not in {BASELINE_FILE}: run "
                "`mise run requirements:generate-lists -- --decision <decision id>`"
            )
        elif entry["digest"] != digests.get(name):
            faults.append(
                f"{name}: changed since it was baselined: set its status to approved "
                "or proposed, or baseline it again with a decision of the founder"
            )
    faults += [
        f"{name}: in {BASELINE_FILE} but not baselined"
        for name in sorted(set(entries) - baselined)
    ]
    for name, entry in sorted(entries.items()):
        decision = entry.get("decision")
        if not decision or not DECISION_ID.match(decision):
            faults.append(f"{name}: the baseline entry has no decision id")
        elif decisions is not None and decision not in decisions:
            faults.append(f"{name}: decision {decision} is no record of the founder")
    return faults


def baseline_change_faults(before, after, changed, decision_dir):
    """The baseline changes only with a decision of the founder in the same change. `before`
    and `after` are {requirement: {digest, decision}}, `changed` the paths the change touches,
    `decision_dir` where the decision records are."""
    if before is None:
        return []
    faults = []
    touched = {
        p for p in changed if p.startswith(decision_dir + "/") and p.endswith(".md")
    }
    for name, entry in sorted(after.items()):
        if before.get(name) != entry:
            path = f"{decision_dir}/{entry.get('decision')}.md"
            if path not in touched:
                faults.append(
                    f"{name}: its baseline entry changes without the decision record "
                    f"{entry.get('decision')} in the same change"
                )
    if set(before) - set(after) and not touched:
        faults.append(
            "an entry leaves the baseline without a decision record of the founder "
            "in the same change"
        )
    return faults


def read_baseline(path):
    """{requirement: {digest, decision}} of a baseline file; None when there is no file."""
    if not path.is_file():
        return None
    return parse_baseline(path.read_text())


def parse_baseline(text):
    data = tomllib.loads(text)
    return {
        e["requirement"]: {"digest": e.get("digest"), "decision": e.get("decision")}
        for e in data.get("baselined", [])
    }


def render_baseline(entries):
    lines = [
        "# Generated by `mise run requirements:generate-lists`; never edited by hand.",
        "# The requirements with the status baselined, each with the digest of its text and the",
        "# decision of the founder that baselined it (requirements/requirements-model.md, rule 19).",
        "# It changes only in a pull request that carries that decision record.",
    ]
    for name, entry in sorted(entries.items()):
        lines += [
            "",
            "[[baselined]]",
            f'requirement = "{name}"',
            f'digest = "{entry["digest"]}"',
            f'decision = "{entry["decision"]}"',
        ]
    return "\n".join(lines) + "\n"


def next_baseline(status, digests, entries, decision):
    """The entries to write: every baselined requirement, the unchanged ones as they were,
    the others under `decision`; raises ValueError when one needs a decision and has none."""
    written = {}
    for name in sorted(n for n, s in status.items() if s == "baselined"):
        old = (entries or {}).get(name)
        if old and old["digest"] == digests[name]:
            written[name] = old
        elif decision:
            written[name] = {"digest": digests[name], "decision": decision}
        else:
            raise ValueError(
                f"{name} is new or changed in the baseline: pass --decision"
            )
    return written


def read_unframed(path):
    if not path.is_file():
        return None
    return tomllib.loads(path.read_text()).get("unframed", [])


def read_inspections(path):
    if not path.is_file():
        return None
    return tomllib.loads(path.read_text()).get("inspections", [])


def render_inspections(names):
    lines = [
        "# Generated by `mise run requirements:generate-lists`; the list only shrinks.",
        "# The verifications that are no test (requirements/requirements-model.md, rule 20) whose",
        "# record waits for a real act of inspection, analysis or demonstration. A name leaves",
        "# the list when its record is written; none is added.",
        *(
            ["inspections = ["] + [f'  "{n}",' for n in names] + ["]"]
            if names
            else ["inspections = []"]
        ),
    ]
    return "\n".join(lines) + "\n"


def render_unframed(names):
    lines = [
        "# Generated by `mise run requirements:generate-lists`; the list only shrinks.",
        "# The requirements that existed before the rule that a requirement frames a concern",
        "# (requirements/requirements-model.md, rule 16) and frame none yet. A requirement leaves",
        "# the list when it frames a concern; none is added.",
        "unframed = [",
        *[f'  "{n}",' for n in names],
        "]",
    ]
    return "\n".join(lines) + "\n"


# ---- Reading the repository -------------------------------------------------------------


def git(root, *arguments):
    result = subprocess.run(
        ["git", *arguments], cwd=root, check=False, capture_output=True, text=True
    )
    return result.stdout if result.returncode == 0 else None


def base_revision(root, given=None):
    """The revision the change started from, or None."""
    given = given or os.environ.get("REQUIREMENTS_BASE_REF")
    candidate = given or "origin/main"
    merged = git(root, "merge-base", "HEAD", candidate)
    return merged.strip() if merged else None


def changed_paths(root, base):
    """The paths, relative to the root of the repository, that the change touches."""
    listed = git(root, "diff", "--name-only", "--no-renames", base, "--")
    untracked = git(root, "ls-files", "--full-name", "--others", "--exclude-standard")
    return set((listed or "").split()) | set((untracked or "").split())


def text_at(root, base, path):
    """The content of a file at a revision, or None when it did not exist."""
    return git(root, "show", f"{base}:{repository_path(root, path)}")


def repository_path(root, path):
    """A path relative to the root of the git repository."""
    top = Path(git(root, "rev-parse", "--show-toplevel").strip()).resolve()
    return Path(path).resolve().relative_to(top).as_posix()


def decision_ids(folder):
    if not folder.is_dir():
        return None
    return {p.stem for p in folder.glob("*.md")}


def model_facts(model):
    docs = requirement_docs(model)
    found = characteristics(model)
    framed = framed_concerns(model)
    held = assumptions(model)
    found_thresholds = thresholds(model)
    held_sources = sources(model)
    digests = {
        name: requirement_digest(
            name, docs, found_thresholds, held, framed, held_sources, found
        )
        for name in docs
    }
    return docs, found, framed, held, found_thresholds, digests


def run_check(root, model_dir, decision_dir, base=None, today=None):
    model = export_model(model_dir, root)
    folder = root / model_dir
    docs, found, framed, held, found_thresholds, digests = model_facts(model)
    requirements = set(docs)
    unframed = read_unframed(folder / UNFRAMED_FILE) or []
    inspections = read_inspections(folder / INSPECTIONS_FILE) or []
    entries = read_baseline(folder / BASELINE_FILE) or {}
    faults = {
        "concerns": concern_faults(concerns(model), framed),
        "framing": framing_faults(requirements, framed, unframed),
        "assumptions": assumption_faults(held),
        "methods": method_faults(
            verification_methods(model),
            verifications(model),
            read_records(folder / "records"),
            today or datetime.date.today(),
            inspections,
        ),
        "duplicates": duplicate_faults(docs),
        "thresholds": threshold_faults(found_thresholds),
        "baseline": baseline_faults(
            statuses({n: found.get(n, []) for n in requirements}),
            digests,
            entries,
            decision_ids(decision_dir),
        ),
    }
    notes = []
    revision = base_revision(root, base)
    if revision is None:
        notes.append("no base revision: the lists are not compared with the base")
    else:
        before = text_at(root, revision, folder / UNFRAMED_FILE)
        faults["growth"] = growth_faults(
            tomllib.loads(before).get("unframed", []) if before else None,
            unframed,
            UNFRAMED_FILE,
        )
        earlier = text_at(root, revision, folder / INSPECTIONS_FILE)
        faults["inspections-growth"] = growth_faults(
            tomllib.loads(earlier).get("inspections", []) if earlier else None,
            inspections,
            INSPECTIONS_FILE,
        )
        old = text_at(root, revision, folder / BASELINE_FILE)
        faults["baseline-change"] = baseline_change_faults(
            parse_baseline(old) if old else None,
            entries,
            changed_paths(root, revision),
            repository_path(root, decision_dir),
        )
    for note in notes:
        print(f"requirements:check-set: note: {note}")
    count = 0
    for area, lines in faults.items():
        for line in lines:
            count += 1
            print(f"requirements:check-set: {area}: {line}", file=sys.stderr)
    return 1 if count else 0


def run_generate(root, model_dir, decision):
    model = export_model(model_dir, root)
    folder = root / model_dir
    docs, found, framed, _held, _thresholds, digests = model_facts(model)
    previous = read_unframed(folder / UNFRAMED_FILE)
    (folder / UNFRAMED_FILE).write_text(
        render_unframed(next_unframed(set(docs), framed, previous))
    )
    methods = verification_methods(model)
    before = read_inspections(folder / INSPECTIONS_FILE)
    (folder / INSPECTIONS_FILE).write_text(
        render_inspections(
            next_inspections(methods, read_records(folder / "records"), before)
        )
    )
    status = statuses({n: found.get(n, []) for n in docs})
    try:
        entries = next_baseline(
            status, digests, read_baseline(folder / BASELINE_FILE), decision
        )
    except ValueError as error:
        print(f"requirements:generate-lists: {error}", file=sys.stderr)
        return 1
    (folder / BASELINE_FILE).write_text(render_baseline(entries))
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("command", choices=("check", "generate"))
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--model", default="requirements")
    parser.add_argument(
        "--decision-dir",
        default="../architecture/decisions",
        help="the decision records of the founder, relative to the root",
    )
    parser.add_argument("--base", default=None)
    parser.add_argument("--decision", default=None)
    args = parser.parse_args()
    root = Path(args.root).resolve()
    if args.command == "generate":
        sys.exit(run_generate(root, args.model, args.decision))
    sys.exit(
        run_check(root, args.model, (root / args.decision_dir).resolve(), args.base)
    )


if __name__ == "__main__":
    main()
