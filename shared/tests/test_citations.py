"""Every citation of a rule of a skill finds a rule of that number in that skill.

What it proves: a cited number exists. What it does not: that it is the rule meant,
so a citation that lands on a different existing rule is caught only by a reader,
the judge; that is why citing a rule by a stable name is proposed (the learning
2026-11-29-a-rule-was-its-position-in-a-list-a-tool-rewrites). It reads every text
file the repository holds that can cite a rule (Markdown, the model, Python, TOML,
YAML, the scripts of mise-tasks), in the forms the repository uses.
"""

import re

from sysml_model import ROOT

SKILLS = ROOT / "skills"
IGNORED = {".git", ".cache", ".venv", "node_modules", "__pycache__"}
SUFFIXES = {".md", ".sysml", ".py", ".toml", ".yml", ".yaml"}
THIS_FILE = "tests/test_citations.py"
NUMBERS = r"rules? (\d+)(?: (to|and) (\d+))?"
BY_PATH = re.compile(r"skills/([a-z][a-z-]*)/SKILL\.md`?,? " + NUMBERS)
OF_PATH = re.compile(NUMBERS + r" of `?skills/([a-z][a-z-]*)/SKILL\.md")
OF_SKILL = re.compile(NUMBERS + r" of the skill ([a-z][a-z-]*)")
UNNAMED = re.compile(r"\b[Rr]" + NUMBERS[1:])


def rules_of(text):
    """The numbers of the rules of a skill: the numbered lines of its Rules section."""
    section = text.split("## Rules", 1)[-1].split("\n## ", 1)[0]
    return {int(m[1]) for m in re.finditer(r"^(\d+)\. ", section, re.MULTILINE)}


def cited(path, text, stems):
    """[(skill, first, how, last)] of every citation in a text: with the skill named
    by its path, by 'of the skill', by its bare name, or, inside a skill, unnamed."""
    text = re.sub(r"\s+", " ", text)
    found = []
    for pattern, order in ((BY_PATH, (1, 2, 3, 4)), (OF_PATH, (4, 1, 2, 3))):
        found += [tuple(m[i] for i in order) for m in pattern.finditer(text)]
        text = pattern.sub("", text)
    found += [(m[4], m[1], m[2], m[3]) for m in OF_SKILL.finditer(text)]
    text = OF_SKILL.sub("", text)
    bare = re.compile(r"\b(" + "|".join(map(re.escape, stems)) + r"),? r(ule \d+)")
    found += [(m[1], m[2][4:], None, None) for m in bare.finditer(text)]
    text = bare.sub("", text)
    if path.startswith("skills/"):
        own = path.split("/")[1]
        found += [(own, *(m[1], m[2], m[3])) for m in UNNAMED.finditer(text)]
    return [(s, int(f), h, last) for s, f, h, last in found]


def citation_faults(files, skills):
    """files: {path: text}; skills: {name: set of rule numbers}."""
    faults = []
    for path, text in sorted(files.items()):
        for skill, first, how, last in cited(path, text, sorted(skills)):
            if skill not in skills:
                faults.append(f"{path}: cites the skill {skill}, which does not exist")
                continue
            wanted = [first]
            if how == "and":
                wanted.append(int(last))
            if how == "to":
                wanted = range(first, int(last) + 1)
            faults += [
                f"{path}: cites rule {n} of {skill}, which has rules {sorted(skills[skill])}"
                for n in wanted
                if n not in skills[skill]
            ]
    return faults


def repository_files():
    held = {}
    for p in sorted(ROOT.rglob("*")):
        relative = p.relative_to(ROOT)
        if (
            not p.is_file()
            or IGNORED & set(relative.parts)
            or str(relative) == THIS_FILE
        ):
            continue
        if p.suffix in SUFFIXES or relative.parts[0] == "mise-tasks":
            held[str(relative)] = p.read_text()
    return held


def test_rule_citations_resolve():
    skills = {
        p.parent.name: rules_of(p.read_text())
        for p in sorted(SKILLS.glob("*/SKILL.md"))
    }
    assert skills["running-tests"], "no rule found in a skill"
    held = repository_files()
    assert {"requirements/shared.sysml", "mise-tasks/lots/lots_tool.py"} <= set(held)
    faults = citation_faults(held, skills)
    assert not faults, faults


def test_rule_citations_resolve_detects_violation():
    skills = {"a-skill": {1, 2, 3}, "other": {1}}

    def faults(text, path="f.md"):
        return citation_faults({path: text}, skills)

    assert faults("see `skills/a-skill/SKILL.md`, rule 2.") == []
    assert faults("rules 1 to 3 of `skills/a-skill/SKILL.md`") == []
    assert faults("rule 2 of the skill a-skill") == []
    assert faults("skill: other, rule 1 (written)") == []
    assert faults("as in (rule 3)", "skills/a-skill/SKILL.md") == []
    assert faults("skills/a-skill/SKILL.md,\n rule 4")
    assert faults("`skills/a-skill/SKILL.md`, rules 2 to 5")
    assert faults("`skills/a-skill/SKILL.md`, rules 1 and 9")
    assert faults("rule 12 of `skills/other/SKILL.md`")
    assert faults("rule 9 of the skill a-skill")
    assert faults("a-skill, rule 7")
    assert faults("`skills/gone/SKILL.md`, rule 1")
    assert faults("as in (rule 7)", "skills/a-skill/SKILL.md")
    assert faults("a note says rule 7", "mise-tasks/x/y.py") == [], (
        "unnamed, outside a skill"
    )
    text = "1. **A rule.**\n2. Unverified: **b**\n\n## Questions\n\n9. **Not a rule.**"
    assert rules_of("## Rules\n\n" + text) == {1, 2}
    # The limit: a number that exists in the skill passes, whether or not it is the
    # rule meant. A reader, the judge, catches it.
    assert faults("rules 2 to 3 of `skills/a-skill/SKILL.md`") == []
