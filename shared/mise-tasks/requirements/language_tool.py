"""The language of requirement text (requirements/requirements-model.md, rule 14).

  language_tool.py [--root DIR] [--model DIR] [--allow FILE]

A requirement is read by agents and by people who must test it, so its statement avoids
what cannot be tested or leaves a way out. Six rules, each a function of the text:
- vague: a word or phrase that no test can decide ("fast", "adequate", "user-friendly");
- escape: a clause that lets the statement not hold ("if possible", "as appropriate");
- undetermined: a placeholder left in the text ("TBD");
- no-shall and many-shall: a requirement states exactly one "shall";
- passive: "shall be <done>" with no actor named by "by", where a person cannot tell who
  must do it.

The word lists are this repository's own. A finding is lifted only by an entry of the allow
file (default `<model>/language-allow.toml`):

  [[allow]]
  requirement = "everyRequirementHasSource"
  rule = "many-shall"
  term = "shall"          # optional: only this term; without it, every finding of the rule
  reason = "Three outcomes of one check, each a case of the same statement"

An entry needs a reason of at least four words, must name a requirement of the model, and
must lift a finding that exists: a stale entry is a fault.

Standard library only; the model is read through its JSON export.
"""

import argparse
import os
import re
import sys
import tomllib
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE)]

from sysml_reader import export_model, requirement_docs

RULES = ("vague", "escape", "undetermined", "no-shall", "many-shall", "passive")

VAGUE = (
    "adequate",
    "adequately",
    "appropriate",
    "appropriately",
    "approximately",
    "best",
    "better",
    "easy",
    "easily",
    "effective",
    "effectively",
    "efficient",
    "efficiently",
    "fast",
    "faster",
    "flexible",
    "friendly",
    "good",
    "improved",
    "intuitive",
    "many",
    "maximise",
    "maximize",
    "minimise",
    "minimize",
    "normally",
    "optimal",
    "optimise",
    "optimize",
    "quick",
    "quickly",
    "reasonable",
    "reasonably",
    "robust",
    "several",
    "some",
    "sufficient",
    "sufficiently",
    "suitable",
    "timely",
    "usually",
    "various",
    "and/or",
    "etc",
    "and so on",
    "state of the art",
    "user-friendly",
)
ESCAPE = (
    "if possible",
    "where possible",
    "when possible",
    "as far as possible",
    "to the extent possible",
    "to the extent practical",
    "if practical",
    "if feasible",
    "if necessary",
    "as necessary",
    "as appropriate",
    "as applicable",
    "where applicable",
    "if applicable",
    "at the discretion",
    "as needed",
    "where appropriate",
    "unless otherwise",
    "may be",
    "should",
)
UNDETERMINED = ("tbd", "tbc", "tbr", "to be determined", "to be confirmed")

# Past participles that do not end in -ed or -en.
IRREGULAR = {
    "built",
    "found",
    "held",
    "kept",
    "made",
    "read",
    "run",
    "sent",
    "set",
    "shown",
    "written",
    "put",
    "left",
    "lost",
    "paid",
    "taken",
    "given",
    "done",
}
PARTICIPLE_NOT = {"seen", "open", "green", "token", "even", "when", "then", "often"}
SENTENCE_END = re.compile(r"[.;:]\s")


def normalise(text):
    """The statement on one line, without the leading stars of a comment block."""
    return re.sub(r"\s*\n\s*\*?\s*", " ", text).strip()


def _term(term, text):
    pattern = r"(?<![\w-])" + re.escape(term) + r"(?![\w-])"
    return [m.start() for m in re.finditer(pattern, text, re.IGNORECASE)]


def findings(text):
    """[(rule, term)] of one requirement statement; a term found twice is found twice."""
    text = normalise(text)
    found = []
    for rule, words in (
        ("vague", VAGUE),
        ("escape", ESCAPE),
        ("undetermined", UNDETERMINED),
    ):
        for word in words:
            found += [(rule, word)] * len(_term(word, text))
    shalls = len(_term("shall", text))
    if shalls == 0:
        found.append(("no-shall", "shall"))
    elif shalls > 1:
        found.append(("many-shall", "shall"))
    found += passives(text)
    return found


def passives(text):
    """`shall be <participle>` (or `shall not be`) whose sentence names no actor with `by`."""
    found = []
    for match in re.finditer(r"\bshall (?:not )?be (\w+)(.*)", text, re.IGNORECASE):
        word = match.group(1).lower()
        participle = (
            word.endswith(("ed", "en")) and word not in PARTICIPLE_NOT
        ) or word in IRREGULAR
        rest = SENTENCE_END.split(match.group(2) + " ", 1)[0]
        if participle and not re.search(r"\bby\b", rest, re.IGNORECASE):
            found.append(("passive", f"be {word}"))
    return found


def read_allow(path):
    """[(entry, fault)]: the entries of the allow file, with their own faults."""
    if not path.is_file():
        return []
    entries = tomllib.loads(path.read_text()).get("allow", [])
    result = []
    for entry in entries:
        faults = []
        if not entry.get("requirement"):
            faults.append("an allow entry has no requirement")
        if entry.get("rule") not in RULES:
            faults.append(f"an allow entry has no rule of {RULES}")
        if len(str(entry.get("reason", "")).split()) < 4:
            faults.append(
                f"allow {entry.get('requirement')}/{entry.get('rule')}: a reason of at least four words is needed"
            )
        result.append((entry, faults))
    return result


def language_faults(docs, allow):
    """The faults of {requirement: text} given the entries `allow` of the allow file."""
    faults, used = [], set()
    entries = [e for e, _ in allow]
    for _, entry_faults in allow:
        faults += entry_faults
    for requirement in sorted(docs):
        for rule, term in sorted(set(findings(docs[requirement]))):
            lifted = [
                i
                for i, e in enumerate(entries)
                if e.get("requirement") == requirement
                and e.get("rule") == rule
                and e.get("term", term) == term
            ]
            if lifted:
                used.update(lifted)
                continue
            faults.append(f"{requirement}: {rule}: {term!r}")
    for i, entry in enumerate(entries):
        if entry.get("requirement") not in docs:
            faults.append(f"allow: {entry.get('requirement')} is not a requirement")
        elif i not in used and not allow[i][1]:
            faults.append(
                f"allow: {entry['requirement']}/{entry['rule']} lifts no finding, remove it"
            )
    return faults


def run(root, model_dir="requirements", allow_file=None):
    docs = requirement_docs(export_model(model_dir, root))
    path = Path(allow_file) if allow_file else root / model_dir / "language-allow.toml"
    faults = language_faults(docs, read_allow(path))
    for line in faults:
        print(f"requirements:language: {line}", file=sys.stderr)
    return 1 if faults else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--root", default=os.environ.get("MISE_PROJECT_ROOT") or os.getcwd()
    )
    parser.add_argument("--model", default="requirements")
    parser.add_argument("--allow", default=None, help="the allow file")
    args = parser.parse_args()
    sys.exit(run(Path(args.root).resolve(), args.model, args.allow))


if __name__ == "__main__":
    main()
