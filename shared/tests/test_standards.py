"""The standards of the organization: the core, the skills and charters, the
learnings register and the review at each promotion. R15 to R21.

The quality of a standard (one fact one home, a rule that says what and why) is
judged by the review of a model (skills/reviewing-standards/SKILL.md), not here; these
are the checks that can be deterministic.
"""

import os
import re
import shlex
import subprocess
import tomllib
import warnings
from pathlib import Path

import generate_tool
import pytest
from sysml_model import ROOT, thresholds

# The decisions, the learnings and the review reports are in cocreiamo/architecture,
# which runs these checks from its `shared/` pointer with RECORDS_ROOT set to its own
# root (its `mise run records:check`). Here, without it, the checks of the records skip.
RECORDS = Path(os.environ["RECORDS_ROOT"]) if os.environ.get("RECORDS_ROOT") else None


@pytest.fixture
def records():
    if RECORDS is None:
        pytest.skip("the records are in cocreiamo/architecture: set RECORDS_ROOT")
    return RECORDS


# ---- A reader for the flat front matter of our files -----------------------------


def front_matter(text):
    """The front matter of a document as {key: scalar, list or map}, or None when there
    is none (the reader of mise-tasks/generate/generate_tool.py)."""
    parsed = generate_tool.parse(text)
    return None if parsed is None else parsed[0]


def limit(model, requirement, name):
    value, unit = thresholds(model)[requirement][name]
    assert unit is None, f"{name} is a count and has no unit"
    return int(value)


# ---- R15: the core stays within its budget ---------------------------------------

CORE = ROOT / "agents" / "core.md"
FOUNDER = ROOT / "agents" / "founder.md"


def core_size_alerts(data, max_bytes):
    """An alert, not a fault: the context every session loads is over its threshold."""
    return [f"{len(data)} bytes, over {max_bytes}"] * (len(data) > max_bytes)


AGENTS = ROOT / "AGENTS.md"


def test_R15_core_within_budget(model):
    alerts = [
        f"agents/core.md: {a}"
        for a in core_size_alerts(
            CORE.read_bytes(), limit(model, "R15", "maxCoreBytes")
        )
    ] + [
        f"AGENTS.md: {a}"
        for a in core_size_alerts(
            AGENTS.read_bytes(), limit(model, "R15", "maxAgentsBytes")
        )
    ]
    for alert in alerts:
        warnings.warn(
            f"always-loaded context over its threshold: {alert}", stacklevel=1
        )


def test_R15_core_within_budget_detects_violation():
    assert core_size_alerts(b"x" * 10, 10) == []
    assert core_size_alerts(b"x" * 11, 10)
    with pytest.warns(UserWarning):
        warnings.warn("always-loaded context over its threshold", stacklevel=1)


# ---- R16: every core line names what enforces it ------------------------------------

# The moments of the work and the checks that can enforce a rule.
ENFORCERS = {
    "brief",
    "hand-back",
    "postmortem",
    "pull request",
    "promotion",
    "check",
    "model",
}
ENFORCED = re.compile(r"^- .+ \(enforced: ([a-z -]+(?:, [a-z -]+)*)\)$")


def core_line_faults(text, max_line_bytes):
    """A rule line (starting with `- `) that is too long, that does not end with
    `(enforced: <enforcer>, ...)` or that names an unknown enforcer; and a core
    with no rule line."""
    lines = [line for line in text.splitlines() if line.startswith("- ")]
    faults = [] if lines else ["the core has no rule line"]
    for line in lines:
        if len(line.encode()) > max_line_bytes:
            faults.append(f"over {max_line_bytes} bytes: {line[:40]}")
        match = ENFORCED.match(line)
        if not match:
            faults.append(f"names no enforcer: {line[:40]}")
            continue
        unknown = set(match[1].split(", ")) - ENFORCERS
        if unknown:
            faults.append(f"unknown enforcer {sorted(unknown)}: {line[:40]}")
    return faults


def test_R16_core_lines_name_enforcer(model):
    faults = core_line_faults(CORE.read_text(), limit(model, "R16", "maxCoreLineBytes"))
    assert not faults, faults


def test_R16_core_lines_name_enforcer_detects_violation():
    good = "- A rule. (enforced: check, brief)\n"
    assert core_line_faults(good, 100) == []
    assert core_line_faults(good, 10)
    assert core_line_faults("- A rule.\n", 100)
    assert core_line_faults("- A rule. (enforced: hope)\n", 100)
    assert core_line_faults("No rule here.\n", 100)


# ---- R17, R18, R20: the learnings register ---------------------------------------------

LEARNING_FIELDS = [
    "id",
    "date",
    "observed_by",
    "observed",
    "evidence",
    "proposed_home",
    "status",
]
# Roles that observe: never a person.
ROLES = {
    "author",
    "reviewer",
    "copilot",
    "platform",
    "product",
    "anima-team",
}
HOMES = {
    "skill",
    "charter",
    "template",
    "check",
    "gap",
    "register",
    "decision",
    "postmortem",
    "core",
}
STATUS = re.compile(
    r"^(captured|promoted to \S+ at (?:[0-9a-f]{7,40}|\#\d+)|rejected: .+)$"
)
DATE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def learning_faults(fields):
    """Faults of one learning's fields (a mapping, or None without front matter)."""
    if fields is None:
        return ["no front matter"]
    faults = [f"missing field {k}" for k in LEARNING_FIELDS if not fields.get(k)]
    if faults:
        return faults
    if not DATE.match(fields["date"]):
        faults.append(f"date {fields['date']!r} is not YYYY-MM-DD")
    if fields["observed_by"] not in ROLES:
        faults.append(f"observed_by {fields['observed_by']!r} is not a role")
    if not isinstance(fields["evidence"], list):
        faults.append("evidence is not a list")
    home = re.split(r"[:,]", fields["proposed_home"])[0].strip()
    if home not in HOMES:
        faults.append(f"proposed_home {home!r} is not one of {sorted(HOMES)}")
    if not STATUS.match(fields["status"]):
        faults.append(f"status {fields['status']!r} is not valid")
    return faults


def register(records):
    """{file stem: front matter} of the register."""
    return {
        p.stem: front_matter(p.read_text())
        for p in sorted((records / "learnings").glob("*.md"))
    }


def test_R17_learnings_well_formed(records):
    entries = register(records)
    template = front_matter(
        (ROOT / "references" / "templates" / "learning.md").read_text()
    )
    faults = [f"template: {f}" for f in learning_faults(template)]
    for stem, fields in entries.items():
        faults += [f"{stem}: {f}" for f in learning_faults(fields)]
    assert not faults, faults


def test_R17_learnings_well_formed_detects_violation():
    good = {
        "id": "2026-01-01-x",
        "date": "2026-01-01",
        "observed_by": "author",
        "observed": "o",
        "evidence": ["e"],
        "proposed_home": "skill: x",
        "status": "captured",
    }
    assert learning_faults(good) == []
    assert learning_faults(None)
    text = '---\na: b\nl:\n  - "x"\n  - y\ne: []\n---\nbody\n'
    assert front_matter(text) == {"a": "b", "l": ["x", "y"], "e": []}
    assert front_matter("no front matter") is None
    assert learning_faults({**good, "evidence": []})
    assert learning_faults({**good, "date": "yesterday"})
    assert learning_faults({**good, "observed_by": "Some Person"})
    assert learning_faults({**good, "proposed_home": "memory"})
    assert learning_faults({**good, "proposed_home": "register: a line"}) == []
    assert learning_faults({**good, "status": "done"})
    assert learning_faults({**good, "status": "promoted to x at nowhere"})
    assert learning_faults({**good, "status": "promoted to x.md at abc1234"}) == []
    assert learning_faults({**good, "status": "promoted to x.md at #12"}) == []
    qualified = "promoted to org/repo/naming.toml at #12"
    assert learning_faults({**good, "status": qualified}) == []
    assert learning_faults({**good, "status": "promoted to x.md at #"})
    assert learning_faults({**good, "status": "rejected: not general"}) == []
    assert learning_faults({**good, "status": "rejected: "})


def id_faults(entries):
    """entries: list of (file stem, id). The id is the file name; none repeats."""
    faults = [f"{s}: id is {i!r}" for s, i in entries if s != i]
    ids = [i for _, i in entries]
    faults += [f"id {i} repeats" for i in sorted(set(ids)) if ids.count(i) > 1]
    return faults


def test_R18_learning_ids_unique(records):
    entries = [(s, (f or {}).get("id")) for s, f in register(records).items()]
    assert not id_faults(entries)


def test_R18_learning_ids_unique_detects_violation():
    assert id_faults([("a", "a"), ("b", "b")]) == []
    assert id_faults([("a", "b")])
    assert id_faults([("a", "a"), ("b", "a")])


def stale_faults(learnings, report_dates, max_reports):
    """learnings: {id: (date, status)}. A learning still captured after more
    reports dated after it than the limit."""
    return [
        f"{i} stays captured through {n} reports"
        for i, (date, status) in sorted(learnings.items())
        if status == "captured"
        and (n := sum(1 for d in report_dates if d > date)) > max_reports
    ]


def test_R20_learnings_not_stale(model, records):
    entries = {
        s: (f["date"], f["status"])
        for s, f in register(records).items()
        if f is not None
    }
    reports = [
        front_matter(p.read_text())["date"]
        for p in (records / "compliance" / "reviews").glob("*.md")
    ]
    faults = stale_faults(
        entries, reports, limit(model, "R20", "maxPromotionsCaptured")
    )
    assert not faults, faults


def test_R20_learnings_not_stale_detects_violation():
    captured = {"a": ("2026-01-01", "captured")}
    reports = ["2026-02-01", "2026-03-01", "2026-04-01"]
    assert stale_faults(captured, reports[:2], 2) == []
    assert stale_faults(captured, reports, 2)
    assert stale_faults({"a": ("2026-01-01", "rejected: x")}, reports, 2) == []
    assert stale_faults(captured, ["2025-12-01"] * 5, 2) == []


# ---- R19: a review report for every promotion --------------------------------------------

REVIEWABLE = re.compile(
    r"^(agents/[^/]+\.md|skills/[^/]+/SKILL\.md|references/templates/[^/]+\.md)$"
)


def report_faults(promotions, reports):
    """promotions: {tag: files of the tree at the tag}; reports: {tag: files the
    report says it reviewed}. Every promotion has a report and the report names
    every standard file the tree had at the promotion."""
    faults = []
    for tag, files in sorted(promotions.items()):
        if tag not in reports:
            faults.append(f"{tag}: no review report")
            continue
        missed = sorted(f for f in files if REVIEWABLE.match(f))
        missed = [f for f in missed if f not in reports[tag]]
        faults += [f"{tag}: report does not name {f}" for f in missed]
    return faults


def git(*args):
    return subprocess.run(
        ["git", *args], cwd=ROOT, check=True, capture_output=True, text=True
    ).stdout.split()


def test_R19_review_report_per_promotion(records):
    # A promotion is a version tag. Without one (no promotion yet, or a clone
    # without tags) nothing is required: Unverified against a real promotion.
    promotions = {
        tag: set(git("ls-tree", "-r", "--name-only", tag))
        for tag in git("tag", "--list", "v*")
    }
    reports = {}
    for path in (records / "compliance" / "reviews").glob("*.md"):
        fields = front_matter(path.read_text())
        reports[fields["promotion"]] = set(fields["reviewed"])
    assert not report_faults(promotions, reports)


def test_R19_review_report_per_promotion_detects_violation():
    tree = {"skills/a/SKILL.md", "docs/x.md"}
    assert report_faults({"v1": tree}, {"v1": {"skills/a/SKILL.md"}}) == []
    assert report_faults({"v1": tree}, {})
    assert report_faults({"v1": tree}, {"v1": set()})
    assert report_faults({}, {}) == []


# ---- R21: skills and charters --------------------------------------------------------------

SKILL_METADATA = {"family", "paths"}
SKILL_FAMILIES = {"organization", "technology"}
SKILL_SECTIONS = [
    "## Use this when",
    "## Rules",
    "## Questions to answer before proposing",
    "## Where the result goes",
]
SOURCES_HEADING = "## Sources"
SOURCE_ENTRY = re.compile(
    r"^- https?://\S+: .+ Read \d{4}-\d{2}-\d{2}, .*version \S.*\.$"
)
CHARTER_KEYS = {
    "name",
    "description",
    "kind",
    "status",
    "model-class",
    "tools",
    "skills",
}
CHARTER_REQUIRED = CHARTER_KEYS - {"skills"}
ROLE_KEYS = {"name", "description", "kind", "model-class", "tools", "skills"}
ROLE_REQUIRED = ROLE_KEYS - {"skills"}
ENVIRONMENT_KEYS = {"name", "description", "kind"}


def skill_faults(stem, text):
    """The own rules of a skill of the organization: the metadata it keeps, its family, its
    sections and its size. The open format itself is `skillsFollowTheOpenFormat`."""
    fields = front_matter(text)
    metadata = fields.get("metadata") if fields else None
    if not isinstance(metadata, dict) or set(metadata) != SKILL_METADATA:
        return ["metadata keys are not " + ", ".join(sorted(SKILL_METADATA))]
    faults = []
    if metadata["family"] not in SKILL_FAMILIES:
        faults.append(f"family {metadata['family']!r}")
    elif (metadata["family"] == "technology") != stem.startswith("using-"):
        faults.append(
            f"family {metadata['family']!r}: a skill named using-<tool> is a "
            "technology skill, and only such a skill is"
        )
    headings = [line for line in text.splitlines() if line.startswith("## ")]
    technology = metadata["family"] == "technology"
    sourced = SOURCES_HEADING in headings
    expected = SKILL_SECTIONS + [SOURCES_HEADING] * (technology or sourced)
    if headings != expected:
        faults.append(f"sections are {headings}")
    if sourced:
        faults += source_entry_faults(text)
    return faults


def source_entry_faults(text):
    """The entries of `## Sources`: a URL, what it covers, the day read and the
    version of the tool (skills/writing-standards/SKILL.md, rule 21)."""
    section = text.split(SOURCES_HEADING + "\n", 1)[1]
    lines = [line for line in section.splitlines() if line.strip()]
    faults = [
        f"Sources entry is malformed: {line!r}"
        for line in lines
        if not SOURCE_ENTRY.match(line)
    ]
    return faults or ([] if lines else ["Sources lists no page"])


def charter_faults(stem, text):
    fields = front_matter(text)
    if fields is None or not CHARTER_REQUIRED <= set(fields) <= CHARTER_KEYS:
        return ["front matter keys are not " + ", ".join(sorted(CHARTER_KEYS))]
    faults = []
    if fields["name"] != stem:
        faults.append(f"name {fields['name']!r} is not the file name")
    if fields["kind"] != "charter":
        faults.append(f"kind {fields['kind']!r}")
    if fields["status"] not in {"draft", "reviewed"}:
        faults.append(f"status {fields['status']!r}")
    return faults


def test_R21_standards_files_well_formed():
    faults = []
    for path in sorted((ROOT / "skills").glob("*/SKILL.md")):
        faults += [
            f"{path.parent.name}: {f}"
            for f in skill_faults(path.parent.name, path.read_text())
        ]
    for path in sorted((ROOT / "agents").glob("*.md")):
        if path.stem not in {"core", "founder", "agent-model"}:
            faults += [
                f"{path.name}: {f}" for f in charter_faults(path.stem, path.read_text())
            ]
    for directory, kind in (("roles", "role"), ("environments", "environment")):
        for path in sorted((ROOT / directory).glob("*.md")):
            faults += [
                f"{directory}/{path.name}: {f}"
                for f in kinded_faults(path.stem, path.read_text(), kind)
            ]
    faults += [
        f"agent-model.md: {f}"
        for f in kinded_faults(
            "agent-model", (ROOT / "agents" / "agent-model.md").read_text(), "model"
        )
    ]
    faults += [
        f"founder.md: {f}"
        for f in kinded_faults("founder", FOUNDER.read_text(), "principal")
    ]
    assert not faults, faults


def kinded_faults(stem, text, kind):
    """A role or an environment profile: its front matter keys, the name of the file
    and the kind."""
    keys, required = {
        "role": (ROLE_KEYS, ROLE_REQUIRED),
        "model": (ENVIRONMENT_KEYS | {"status"}, ENVIRONMENT_KEYS),
    }.get(kind, (ENVIRONMENT_KEYS, ENVIRONMENT_KEYS))
    fields = front_matter(text)
    if fields is None or not required <= set(fields) <= keys:
        return ["front matter keys are not " + ", ".join(sorted(keys))]
    faults = []
    if fields["name"] != stem:
        faults.append(f"name {fields['name']!r} is not the file name")
    if fields["kind"] != kind:
        faults.append(f"kind {fields['kind']!r} is not {kind}")
    return faults


GOOD_SKILL = (
    "---\nname: s\ndescription: d\nmetadata:\n  family: organization\n  paths: x\n---\n"
    + "\n".join(f"{h}\n" for h in SKILL_SECTIONS)
)
GOOD_CHARTER = (
    "---\nname: c\ndescription: d\nkind: charter\nstatus: draft\n"
    "model-class: author\ntools:\n  - read\n---\n"
)


def test_R21_standards_files_well_formed_detects_violation():
    assert skill_faults("s", GOOD_SKILL) == []
    assert skill_faults("s", GOOD_SKILL.replace("  paths: x\n", ""))
    assert skill_faults("s", "# no front matter\n")
    assert skill_faults("s", GOOD_SKILL.replace("## Rules\n", ""))
    assert skill_faults("s", GOOD_SKILL.replace("organization", "product"))
    technology = GOOD_SKILL.replace("organization", "technology")
    assert skill_faults("s", technology)
    assert skill_faults("using-s", GOOD_SKILL.replace("name: s", "name: using-s"))
    sourced = technology.replace("name: s", "name: using-s") + (
        "\n## Sources\n\n- https://example.org/a: what it covers. "
        "Read 2026-12-09, s version 1.2.3.\n"
    )
    assert skill_faults("using-s", sourced) == []
    assert skill_faults("using-s", technology.replace("name: s", "name: using-s"))
    assert skill_faults("using-s", sourced.replace("Read 2026-12-09", "Read today"))
    assert skill_faults("using-s", sourced.replace(", s version 1.2.3", ""))
    assert skill_faults("using-s", sourced.replace("- https://example.org/a", "- a"))
    assert skill_faults("using-s", sourced.split("- https")[0])
    assert skill_faults("s", GOOD_SKILL + "\n## Sources\n")
    assert skill_faults("s", sourced.replace("technology", "organization")) == []
    assert charter_faults("c", GOOD_CHARTER) == []
    assert charter_faults("c", GOOD_CHARTER.replace("draft", "final"))
    assert charter_faults("x", GOOD_CHARTER)
    role = (
        "---\nname: r\ndescription: d\nkind: role\nmodel-class: author\n"
        "tools:\n  - read\n---\n"
    )
    assert kinded_faults("r", role, "role") == []
    assert kinded_faults("r", role, "environment")
    assert kinded_faults("x", role, "role")
    assert kinded_faults("r", "no front matter\n", "role")


# ---- R22: the register of the founder's decisions ---------------------------------------

AWAITING = "awaiting-confirmation"
DECISION_FIELDS = [
    "id",
    "date",
    "decided",
    "supersedes",
    "applied_in",
    "recorded_by",
]
SOURCE = re.compile(
    r"^(the copilot, \d{4}-\d{2}-\d{2}, to be reviewed by the founder"
    r"|learning: \d{4}-\d{2}-\d{2}-[a-z0-9-]+)$"
)
GRANTS = ("authorises", "scope", "class", "end")
ALTERNATIVES_FROM = "2026-12-04"


def source_faults(fields):
    """A record carries exactly one of `words` (the founder's own words: an
    authorisation, a reservation, a change of direction) and `source` (a rule
    that the agents wrote: the learning that observed it, or the copilot, dated,
    to be reviewed); a record that grants anything carries the founder's words."""
    has_words, has_source = bool(fields.get("words")), bool(fields.get("source"))
    if has_words == has_source:
        return ["carries neither or both of `words` and `source`"]
    if has_source and not SOURCE.match(fields["source"]):
        return [f"source {fields['source']!r} is not a learning or the copilot"]
    if has_source and any(fields.get(k) for k in GRANTS):
        return ["a record that grants an authorisation carries the founder's words"]
    return []


def decision_faults(fields, stem, known):
    """Faults of one decision: every field, the words or the source, the id of the
    file name, a date, a role as recorder, a list of places it was applied, and a
    supersedes that is none or a decision of the register."""
    if fields is None:
        return ["no front matter"]
    faults = [f"missing field {k}" for k in DECISION_FIELDS if not fields.get(k)]
    if faults:
        return faults
    faults += source_faults(fields)
    if fields["id"] != stem:
        faults.append(f"id {fields['id']!r} is not the file name")
    if not DATE.match(fields["date"]):
        faults.append(f"date {fields['date']!r} is not YYYY-MM-DD")
    if fields["recorded_by"] not in ROLES:
        faults.append(f"recorded_by {fields['recorded_by']!r} is not a role")
    if fields.get("status", AWAITING) != AWAITING:
        faults.append(f"status {fields['status']!r} is not '{AWAITING}' or absent")
    if not isinstance(fields["applied_in"], list):
        faults.append("applied_in is not a list")
    alternatives = fields.get("alternatives")
    if alternatives is None and fields["date"] >= ALTERNATIVES_FROM:
        faults.append("a record from the form of alternatives has no `alternatives`")
    if alternatives is not None and (
        not isinstance(alternatives, list)
        or not alternatives
        or not all(isinstance(a, str) and a for a in alternatives)
    ):
        faults.append("alternatives is not a list of options considered")
    if fields["supersedes"] != "none" and fields["supersedes"] not in known:
        faults.append(f"supersedes {fields['supersedes']!r} is not a decision")
    return faults


def test_R22_decisions_well_formed(records):
    entries = {
        p.stem: front_matter(p.read_text())
        for p in sorted((records / "decisions").glob("*.md"))
    }
    template = front_matter(
        (ROOT / "references" / "templates" / "decision.md").read_text()
    )
    faults = [
        f"template: {f}" for f in decision_faults(template, template["id"], set())
    ]
    for stem, fields in entries.items():
        faults += [f"{stem}: {f}" for f in decision_faults(fields, stem, set(entries))]
    assert entries, "the register has no decision"
    assert not faults, faults


def test_R22_decisions_well_formed_detects_violation():
    good = {
        "id": "d",
        "date": "2026-01-01",
        "decided": "x",
        "words": "y",
        "supersedes": "none",
        "applied_in": ["z"],
        "recorded_by": "author",
    }
    assert decision_faults(good, "d", set()) == []
    assert decision_faults(None, "d", set())
    assert decision_faults({**good, "words": ""}, "d", set())
    rule = {k: v for k, v in good.items() if k != "words"}
    own = "the copilot, 2026-11-29, to be reviewed by the founder"
    assert decision_faults({**rule, "source": own}, "d", set()) == []
    learned = {**rule, "source": "learning: 2026-11-29-a-rerun-hid-a-race"}
    assert decision_faults(learned, "d", set()) == []
    assert decision_faults(rule, "d", set())
    assert decision_faults({**good, "source": own}, "d", set())
    assert decision_faults({**rule, "source": "the founder, said so"}, "d", set())
    assert decision_faults({**rule, "source": own, "authorises": ["x:y"]}, "d", set())
    assert decision_faults({**rule, "source": own, "scope": "all"}, "d", set())
    assert decision_faults(good, "other", set())
    assert decision_faults({**good, "date": "soon"}, "d", set())
    assert decision_faults({**good, "recorded_by": "A Person"}, "d", set())
    assert decision_faults({**good, "supersedes": "gone"}, "d", set())
    assert decision_faults({**good, "supersedes": "old"}, "d", {"old"}) == []
    assert decision_faults({**good, "status": AWAITING}, "d", set()) == []
    assert decision_faults({**good, "status": "done"}, "d", set())
    later = {**good, "date": ALTERNATIVES_FROM}
    assert decision_faults(later, "d", set())
    assert decision_faults({**later, "alternatives": []}, "d", set())
    assert decision_faults({**later, "alternatives": "none"}, "d", set())
    assert decision_faults({**later, "alternatives": ["x: too slow"]}, "d", set()) == []
    assert decision_faults({**good, "alternatives": []}, "d", set())


# ---- R23: the commit moment cannot exceed its budget ------------------------------------


def timeout_faults(workflow, budget_seconds):
    """The call of the check workflow shall pass `timeout-minutes`, within the
    budget."""
    match = re.search(r"^\s+timeout-minutes:\s*(\d+)\s*$", workflow, re.MULTILINE)
    if not match:
        return ["the call passes no timeout-minutes"]
    return [f"{match[1]} minutes exceed the budget of {budget_seconds} s"] * (
        int(match[1]) * 60 > budget_seconds
    )


def test_R23_commit_moment_within_budget(model):
    value, unit = thresholds(model)["R23"]["maxCommitMomentSeconds"]
    assert unit == "s", "the budget is a duration in seconds"
    workflow = (ROOT.parent / ".github" / "workflows" / "ci.yml").read_text()
    assert not timeout_faults(workflow, int(value))


def test_R23_commit_moment_within_budget_detects_violation():
    assert timeout_faults("    with:\n      timeout-minutes: 5\n", 300) == []
    assert timeout_faults("    with:\n      timeout-minutes: 6\n", 300)
    assert timeout_faults("    with:\n      mise-version: 1\n", 300)


# ---- R24, R25: the one-way doors -----------------------------------------------------------

DOORS = ROOT / "standards" / "one-way-doors.toml"
DOOR_IDS = {
    "publish",
    "visibility",
    "delete",
    "settings",
    "apply-live",
    "outside-people",
    "history",
}
DOOR_FIELDS = ["id", "kind", "irreversible_because", "recognise", "example", "instead"]


def load_doors():
    return tomllib.loads(DOORS.read_text())["door"]


FLAGS_WITH_VALUE = {"-X", "--method", "-f", "-F", "--field", "--raw-field", "-H"}
FLAGS_WITH_VALUE |= {"--header", "-q", "--jq", "--input", "--hostname"}


def endpoint_of(line):
    """The endpoint argument of a line that is exactly one `gh api` call, else None:
    no `&`, `;`, `|` or `#` on the line, so no second command and no comment."""
    if re.search(r"[&;|#]", line):
        return None
    try:
        words = shlex.split(line)
    except ValueError:
        return None
    if words[:1] == ["run:"]:
        words = words[1:]
    if words[:2] != ["gh", "api"]:
        return None
    positional, skip = [], False
    for word in words[2:]:
        if skip:
            skip = False
        elif word in FLAGS_WITH_VALUE:
            skip = True
        elif not word.startswith("-"):
            positional.append(word)
    return positional[0] if len(positional) == 1 else None


SHORT_FLAGS_WITH_VALUE = "XfFHq"


def gh_api_calls(line):
    """[(methods, positional arguments)] of each `gh api` call of a line, read from the words
    of the call as a shell splits them: the method from the flags (`-X`, `--method`, in any
    case, quoted, attached or `=`, or combined with short flags as `-iXDELETE`), the
    endpoint from the positional argument. Not seen: a call continued over several lines
    and a method held in a variable."""
    calls = []
    for segment in re.split(r"[;&|]+", line):
        try:
            words = shlex.split(segment)
        except ValueError:
            continue
        for start in range(len(words) - 1):
            if words[start : start + 2] == ["gh", "api"]:
                break
        else:
            continue
        methods, positional, index = [], [], start + 2
        while index < len(words):
            word = words[index]
            index += 1
            if word.startswith("--"):
                name, equals, value = word.partition("=")
                if name == "--method":
                    if not equals and index < len(words):
                        value, index = words[index], index + 1
                    methods.append(value.upper())
                elif name in FLAGS_WITH_VALUE and not equals:
                    index += 1
            elif word.startswith("-") and len(word) > 1:
                for position, letter in enumerate(word[1:], 1):
                    if letter in SHORT_FLAGS_WITH_VALUE:
                        value = word[position + 1 :].lstrip("=")
                        if not value and index < len(words):
                            value, index = words[index], index + 1
                        if letter == "X":
                            methods.append(value.upper())
                        break
            else:
                positional.append(word)
        calls.append((methods, positional))
    return calls


def method_door_matches(door, line):
    """The door names the methods it recognises (`methods`) and, optionally, the endpoint
    they must reach (`method_endpoint`): judged on the parsed words of the call."""
    wanted = {m.upper() for m in door.get("methods", [])}
    pattern = door.get("method_endpoint")
    return any(
        wanted & set(methods)
        and (pattern is None or any(re.search(pattern, p) for p in positional))
        for methods, positional in gh_api_calls(line)
    )


def is_excluded(door, line):
    """The door excludes a call whose own endpoint matches `excluded_endpoint`
    exactly: judged on the endpoint, never on the rest of the line."""
    pattern = door.get("excluded_endpoint")
    endpoint = endpoint_of(line) if pattern else None
    return endpoint is not None and re.fullmatch(pattern, endpoint) is not None


def door_matches(doors, files):
    """{(door id, path)} of the lines of `files` ({path: text}) that a door
    recognises; a comment line is not a command."""
    found = set()
    for path, text in files.items():
        for line in text.splitlines():
            if line.lstrip().startswith("#"):
                continue
            for door in doors:
                if is_excluded(door, line):
                    continue
                if method_door_matches(door, line) or any(
                    re.search(p, line) for p in door["recognise"]
                ):
                    found.add((door["id"], path))
    return found


def unauthorised(matches, authorised):
    return [
        f"{d}:{p} has no decision"
        for d, p in sorted(matches)
        if f"{d}:{p}" not in authorised
    ]


def authorised_doors(decisions):
    """The doors the decisions open: only a decision that carries the founder's
    `words` and is not awaiting confirmation; a record that an agent sourced opens none."""
    return {
        door
        for fields in decisions
        if fields.get("status") != AWAITING and fields.get("words")
        for door in fields.get("authorises", [])
    }


def scanned_files():
    paths = [
        *(ROOT.parent / ".github" / "workflows").glob("*.yml"),
        ROOT / "mise.toml",
        *(
            p
            for p in (ROOT / "mise-tasks").rglob("*")
            if p.is_file() and "__pycache__" not in p.parts
        ),
    ]

    def name(path):
        # A file of this folder by its path in the folder; a root workflow by its path at the root.
        return str(path.relative_to(ROOT if ROOT in path.parents else ROOT.parent))

    return {name(p): p.read_text() for p in paths}


def test_R24_one_way_doors_need_decisions(records):
    authorised = authorised_doors(
        front_matter(path.read_text()) for path in (records / "decisions").glob("*.md")
    )
    matches = door_matches(load_doors(), scanned_files())
    assert not unauthorised(matches, authorised)


def test_R24_one_way_doors_need_decisions_detects_violation():
    doors = [{"id": "history", "recognise": [r"\bgit push\b.*--force\b"]}]
    files = {
        "w.yml": "run: git push --force origin main\n",
        "ok.yml": "run: git push\n",
    }
    matches = door_matches(doors, files)
    assert matches == {("history", "w.yml")}
    assert unauthorised(matches, set())
    assert unauthorised(matches, {"history:w.yml"}) == []
    assert door_matches(doors, {"c.yml": "# git push --force\n"}) == set()
    opens = {"authorises": ["history:w.yml"], "words": "w"}
    assert authorised_doors([opens]) == {"history:w.yml"}
    assert authorised_doors([{"authorises": ["history:w.yml"], "source": "s"}]) == set()
    assert authorised_doors([{**opens, "status": AWAITING}]) == set()


def door_faults(doors):
    faults = []
    ids = [d.get("id") for d in doors]
    if set(ids) != DOOR_IDS or len(ids) != len(set(ids)):
        faults.append(f"the doors are {sorted(map(str, ids))}, not {sorted(DOOR_IDS)}")
    for door in doors:
        name = door.get("id")
        missing = [f"{name}: missing {k}" for k in DOOR_FIELDS if not door.get(k)]
        faults += missing
        if missing:
            continue
        try:
            patterns = [re.compile(p) for p in door["recognise"]]
        except re.error as error:
            faults.append(f"{name}: invalid pattern ({error})")
            continue
        if not any(p.search(door["example"]) for p in patterns):
            faults.append(f"{name}: no pattern catches its example")
    return faults


def test_R25_one_way_doors_list_well_formed():
    assert not door_faults(load_doors())


def test_R25_one_way_doors_list_well_formed_detects_violation():
    doors = [
        {
            "id": i,
            "kind": "k",
            "irreversible_because": "r",
            "recognise": ["x"],
            "example": "x",
            "instead": "i",
        }
        for i in sorted(DOOR_IDS)
    ]
    assert door_faults(doors) == []
    assert door_faults(doors[1:])
    assert door_faults([{**doors[0], "example": "y"}, *doors[1:]])
    assert door_faults([{**doors[0], "recognise": ["("]}, *doors[1:]])
    assert door_faults([{**doors[0], "instead": ""}, *doors[1:]])
    real = load_doors()
    product_add = (
        'gh api --method POST "repos/$repo/issues/$number/labels" -f "labels[]=x"'
    )
    product_remove = 'gh api --method DELETE "repos/$repo/issues/$number/labels/autorelease%3A%20pending"'
    for command in (
        product_add,
        product_remove,
        'gh api --method POST "repos/$owner/${name}/issues/${n}/labels"',
        "gh api --method DELETE repos/$repo/issues/$number/labels/$label",
    ):
        assert door_matches(real, {"p.sh": command}) == set(), command
    for command in (
        'gh api --method DELETE "repos/$repo"',
        'gh api --method DELETE "repos/$repo/git/refs/heads/$branch"',
        'gh api --method DELETE "repos/$repo/issues/$number/labels/$(cmd)"',
        'gh api --method DELETE "repos/$repo/issues/$number/labels/x/../y"',
        'gh api --method POST "repos/$repo/issues/${number:-1}/labels"',
        'gh api --method DELETE "repos/$repo/issues/$number/labels/pre$x"',
        'gh api --method DELETE "$endpoint"',
        'gh api --method DELETE "repos/$repo/issues/$number/labels/$(cmd arg)"',
    ):
        assert ("delete", "p.sh") in door_matches(real, {"p.sh": command}) or (
            "settings",
            "p.sh",
        ) in door_matches(real, {"p.sh": command}), command
    label = "gh api --method POST repos/o/r/issues/7/labels -f 'labels[]=x'"
    unlabel = "gh api --method DELETE repos/o/r/issues/7/labels/x"
    assert door_matches(real, {"a.sh": label}) == set()
    assert door_matches(real, {"a.sh": unlabel}) == set()
    for command, door in (
        ("gh api --method DELETE repos/o/r/git/refs/heads/b && " + unlabel, "delete"),
        (
            "gh api --method DELETE repos/o/r/git/refs/heads/b # repos/o/r/issues/1/labels",
            "delete",
        ),
        ("gh api --method DELETE 'repos/o/r?x=/issues/1/labels'", "delete"),
        (
            "gh api --method DELETE repos/o/r/git/refs/heads/fix/issues/1/labels",
            "delete",
        ),
        ("gh api --method PATCH repos/o/r -f description=issues/1/labels", "settings"),
        ("gh api --method DELETE repos/o/r/issues/1/labels?x=1", "delete"),
        ("gh api --method DELETE repos/o/r/git/refs/heads/b", "delete"),
        ("gh api -X DELETE /orgs/o/packages/container/p", "delete"),
        ("gh api --method DELETE repos/o/r", "delete"),
        ("gh api --method PATCH repos/o/r -f private=false", "settings"),
    ):
        assert (door, "a.sh") in door_matches(real, {"a.sh": command}), command
    ref = "repos/o/r/git/refs/heads/b"
    for spelling in (
        "-X 'DELETE'",
        '--method "DELETE"',
        "-X  DELETE",
        "-iXDELETE",
        "-X delete",
        "--method=delete",
        "-i -X=DELETE",
    ):
        command = f"gh api {spelling} {ref}"
        assert ("delete", "a.sh") in door_matches(real, {"a.sh": command}), command
    for spelling in ("-X 'PATCH'", "-iXPATCH", "--method  put", '-X "POST"'):
        command = f"gh api {spelling} repos/o/r -f private=false"
        assert ("settings", "a.sh") in door_matches(real, {"a.sh": command}), command
    assert gh_api_calls("gh api -X GET repos/o/r -f x=DELETE") == [
        (["GET"], ["repos/o/r"])
    ]
    assert door_matches(real, {"g.sh": "gh api -X GET repos/o/r -f x=DELETE"}) == set()
    for spelling in ("-XDELETE", "-X DELETE", "-X=DELETE", "--method=DELETE"):
        for target in ("repos/o/r", ref):
            command = f"gh api {spelling} {target}"
            assert ("delete", "a.sh") in door_matches(real, {"a.sh": command}), command
    for spelling in ("-X delete", "--method delete", "-Xdelete", "-X=Delete"):
        command = f"gh api {spelling} repos/o/r"
        assert ("delete", "a.sh") in door_matches(real, {"a.sh": command}), command
    for spelling in ("-XPATCH", "-X patch", "--method=patch", "-X=PATCH"):
        command = f"gh api {spelling} repos/o/r -f private=false"
        assert ("settings", "a.sh") in door_matches(real, {"a.sh": command}), command
    for spelling in ("-XPOST", "-X=post", "--method=POST", "--method post"):
        command = f"gh api {spelling} repos/o/r/issues/7/labels -f 'labels[]=x'"
        assert door_matches(real, {"a.sh": command}) == set(), command
    for spelling in ("-XDELETE", "-X delete", "-X=DELETE", "--method=delete"):
        command = f"gh api {spelling} repos/o/r/issues/7/labels/x"
        assert door_matches(real, {"a.sh": command}) == set(), command
        command = f"gh api {spelling} repos/o/r/issues/7/labels/.."
        assert ("delete", "a.sh") in door_matches(real, {"a.sh": command}), command
        command = f"gh api {spelling} repos/o/r/issues/7/labels/."
        assert ("delete", "a.sh") in door_matches(real, {"a.sh": command}), command


# ---- A closed postmortem names its protection ------------------------------------------

POSTMORTEM_FIELDS = ("state", "incident", "protection")
POSTMORTEM_STATES = ("open", "closed")
WORK_STEM = re.compile(r"^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$")


def postmortem_faults(fields, work_stems):
    """What is wrong with the front matter of a postmortem. That the record of the incident
    was written before the fix is for the review: no file shows the order."""
    if fields is None:
        return [f"no front matter with {', '.join(POSTMORTEM_FIELDS)}"]
    faults = [f"missing {k}" for k in ("state", "incident") if not fields.get(k)]
    if fields.get("state") not in POSTMORTEM_STATES:
        faults.append(
            f"state is {fields.get('state')!r}, not one of {POSTMORTEM_STATES}"
        )
    incident = fields.get("incident")
    if incident and incident not in work_stems:
        faults.append(f"incident {incident!r} is no record of work/")
    protection = str(fields.get("protection") or "").strip()
    if fields.get("state") == "closed":
        if not protection:
            faults.append(
                "closed without a protection: name the work item, rule or check"
            )
        elif WORK_STEM.match(protection) and protection not in work_stems:
            faults.append(f"protection {protection!r} is no record of work/")
    return faults


def work_stems_near(records):
    for work in (records / "work", records.parent / "work"):
        if work.is_dir():
            return {p.stem for p in work.glob("*.md")}
    return set()


def test_incident_is_recorded_before_any_fix_and_closed_with_a_protection(records):
    template = front_matter(
        (ROOT / "references" / "templates" / "postmortem.md").read_text()
    )
    stems = work_stems_near(records)
    assert set(template) == set(POSTMORTEM_FIELDS)
    faults = []
    for path in sorted((records / "postmortems").glob("*.md")):
        if path.name != "README.md":
            fields = front_matter(path.read_text())
            faults += [f"{path.name}: {f}" for f in postmortem_faults(fields, stems)]
    assert not faults, faults


def test_incident_is_recorded_before_any_fix_and_closed_with_a_protection_detects_violation():
    stems = {"2026-12-04-an-incident", "2026-12-04-the-protection"}
    good = {
        "state": "closed",
        "incident": "2026-12-04-an-incident",
        "protection": "2026-12-04-the-protection",
    }
    assert postmortem_faults(good, stems) == []
    assert postmortem_faults({**good, "state": "open", "protection": ""}, stems) == []
    assert postmortem_faults({**good, "protection": ""}, stems), "closed, no protection"
    assert postmortem_faults({**good, "protection": "  "}, stems)
    assert postmortem_faults({**good, "protection": "2026-12-04-gone"}, stems)
    assert postmortem_faults({**good, "protection": "mise run x:check"}, stems) == []
    assert postmortem_faults({**good, "incident": "2026-12-04-gone"}, stems)
    assert postmortem_faults({**good, "incident": ""}, stems)
    assert postmortem_faults({**good, "state": "done"}, stems)
    assert postmortem_faults(None, stems)


# ---- A closed incident has a postmortem, a learning or a reason ---------------------------

NO_POSTMORTEM = re.compile(
    r"(?im)^(?:- )?(?:[^\n]*?: )?no postmortem needed: \S+( \S+){2,}"
)


def closed_incident_faults(incidents, postmortem_incidents, learning_texts):
    """The closed incidents (work records of type incident, state done or dropped) that
    leave nothing behind: no postmortem names them, no learning cites them, and no line of
    their Log says `no postmortem needed:` with a reason of at least three words. An open
    incident is not yet due. incidents maps a file stem to (fields, text)."""
    faults = []
    for stem, (fields, text) in sorted(incidents.items()):
        fields = fields or {}
        if fields.get("type") != "incident":
            continue
        if fields.get("state") not in ("done", "dropped"):
            continue
        if stem in postmortem_incidents or NO_POSTMORTEM.search(text):
            continue
        if any(stem in learning for learning in learning_texts):
            continue
        faults.append(
            f"{stem}: closed with no postmortem, no learning that cites it and no "
            "line `no postmortem needed: <reason>`"
        )
    return faults


def test_every_closed_incident_has_a_postmortem_a_learning_or_a_reason(records):
    work = records / "work"
    if not work.is_dir():
        work = records.parent / "work"
    incidents = {}
    for path in sorted(work.glob("*.md")):
        text = path.read_text()
        incidents[path.stem] = (front_matter(text), text)
    postmortems = set()
    for path in (records / "postmortems").glob("*.md"):
        if path.name != "README.md":
            postmortems.add((front_matter(path.read_text()) or {}).get("incident"))
    learnings = [p.read_text() for p in (records / "learnings").glob("*.md")]
    assert not closed_incident_faults(incidents, postmortems, learnings)


def test_every_closed_incident_has_a_postmortem_a_learning_or_a_reason_detects_violation():
    stem = "2026-12-04-a-failed-run"
    fields = {"type": "incident", "state": "done"}
    closed = {stem: (fields, "## Log\n- closed\n")}
    assert closed_incident_faults(closed, set(), [])
    assert closed_incident_faults(closed, {stem}, []) == []
    assert closed_incident_faults(closed, set(), [f"cites work/{stem}.md"]) == []
    line = "- 2026-12-04: no postmortem needed: one run, no data lost\n"
    assert closed_incident_faults({stem: (fields, line)}, set(), []) == []
    assert closed_incident_faults(
        {stem: (fields, "- no postmortem needed: ok\n")}, set(), []
    )
    opened = {stem: ({"type": "incident", "state": "open"}, "")}
    assert closed_incident_faults(opened, set(), []) == []
    other = {stem: ({"type": "work-item", "state": "done"}, "")}
    assert closed_incident_faults(other, set(), []) == []


# ---- R26: a standing authorisation has scope, class and end -----------------------------

END = re.compile(r"^(\d{4}-\d{2}-\d{2}|event: .+|until revoked)$")


def authorisation_faults(fields):
    """A decision that grants anything (a scope, a class, an end or a door it
    opens) carries all three of scope, class and a stated end."""
    keys = ("scope", "class", "end")
    if fields.get("status") == AWAITING:
        return [
            f"a decision awaiting confirmation grants nothing: remove {k}"
            for k in (*keys, "authorises")
            if fields.get(k)
        ]
    if not any(fields.get(k) for k in (*keys, "authorises")):
        return []
    faults = [f"authorising decision without {k}" for k in keys if not fields.get(k)]
    if fields.get("end") and not END.match(fields["end"]):
        faults.append(f"end {fields['end']!r} is not a date, an event or until revoked")
    return faults


def test_R26_authorisations_have_scope_class_end(records):
    faults = []
    for path in sorted((records / "decisions").glob("*.md")):
        faults += [
            f"{path.stem}: {f}"
            for f in authorisation_faults(front_matter(path.read_text()))
        ]
    template = front_matter(
        (ROOT / "references" / "templates" / "decision.md").read_text()
    )
    assert not authorisation_faults(template)
    assert not faults, faults


def test_R26_authorisations_have_scope_class_end_detects_violation():
    full = {"scope": "s", "class": "c", "end": "until revoked"}
    assert authorisation_faults({}) == []
    assert authorisation_faults(full) == []
    assert authorisation_faults({**full, "end": "2026-12-31"}) == []
    assert authorisation_faults({**full, "end": "event: release"}) == []
    assert authorisation_faults({**full, "end": ""})
    assert authorisation_faults({**full, "scope": ""})
    assert authorisation_faults({**full, "class": ""})
    assert authorisation_faults({**full, "end": "soon"})
    assert authorisation_faults({"authorises": ["publish:x"]})
    waiting = {"status": AWAITING}
    assert authorisation_faults(waiting) == []
    assert authorisation_faults({**waiting, "end": "event: the founder confirms"})
    assert authorisation_faults({**waiting, "authorises": ["publish:x"]})


# ---- R27: every line of the founder's profile names its evidence class -----------------

EVIDENCE = re.compile(r"\[(words|inferred)\]$")


def profile_faults(text):
    profile = text.split("\n# The founder team")[0]
    lines = [line for line in profile.splitlines() if line.startswith("- ")]
    faults = [] if lines else ["the profile has no line"]
    faults += [
        f"no evidence class: {line[:40]}" for line in lines if not EVIDENCE.search(line)
    ]
    return faults


def test_R27_founder_profile_marks_evidence():
    assert not profile_faults(FOUNDER.read_text())


def test_R27_founder_profile_marks_evidence_detects_violation():
    assert profile_faults("- A line. [words]\n- Another. [inferred]\n") == []
    assert profile_faults("- A line.\n")
    assert profile_faults("- A line. [guess]\n")
    assert profile_faults("No lines.\n")
    assert profile_faults("- A line. [words]\n- Another.\n# The founder team\n- B.\n")
    assert profile_faults("# The founder team\n- B.\n")
    assert not profile_faults("- A line. [words]\n# The founder team\n- B.\n")
