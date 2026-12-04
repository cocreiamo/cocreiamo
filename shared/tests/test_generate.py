"""The skills in the open format and the files generated from the neutral sources.

Skills follow the Agent Skills specification (agentskills.io/specification); agents and roles
carry machine-readable front matter; `mise run generate` writes what Claude Code reads and
`mise run generate:check` finds any difference. Each check is a function of its inputs; its
companion (`_detects_violation`) feeds it a deliberately wrong input.
"""

import subprocess
import sys

import generate_tool as gt
from sysml_model import ROOT

SKILL = (
    '---\nname: a-skill\ndescription: "Use when x."\nmetadata:\n  family: organization\n'
    '  paths: "a/**, b.toml"\n---\n\n# A skill\n\nBody.\n'
)
ROLE = (
    '---\nname: judge\ndescription: "Reads."\nkind: role\nmodel-class: judge\ntools:\n'
    "  - read\n  - search\n  - shell\nskills:\n  - a-skill\n---\n\n# Judge\n\nText.\n"
)
CHARTER = (
    '---\nname: team\ndescription: "Owns."\nkind: charter\nstatus: draft\n'
    "model-class: author\ntools:\n  - read\n  - edit\n  - web\n---\n\n# Team\n\nText.\n"
)


def source_skills():
    return {
        p.parent.name: p.read_text()
        for p in sorted((ROOT / "skills").glob("*/SKILL.md"))
    }


# ---- skillsFollowTheOpenFormat ------------------------------------------------------------


def open_format_faults(directories, skills):
    """directories: names of everything inside skills/; skills: {directory: text of SKILL.md}."""
    faults = [
        f"skills/{d}: not a directory with SKILL.md"
        for d in directories
        if d not in skills
    ]
    for name, text in sorted(skills.items()):
        faults += [f"skills/{name}: {f}" for f in gt.skill_faults(name, text)]
    return faults


def test_skills_follow_the_open_format():
    skills = source_skills()
    assert skills, "no skill found"
    inside = [p.name for p in (ROOT / "skills").iterdir()]
    assert not open_format_faults(inside, skills)


def test_skills_follow_the_open_format_detects_violation():
    assert open_format_faults(["a-skill"], {"a-skill": SKILL}) == []
    assert open_format_faults(["a-skill", "loose.md"], {"a-skill": SKILL})
    extra = SKILL.replace("metadata:", "family: organization\nmetadata:")
    assert open_format_faults(["a-skill"], {"a-skill": extra})
    assert open_format_faults(["other"], {"other": SKILL})
    assert gt.skill_faults("A-skill", SKILL.replace("a-skill", "A-skill"))
    assert gt.skill_faults("a--skill", SKILL.replace("a-skill", "a--skill"))
    assert gt.skill_faults("a-skill", SKILL.replace("Use when x.", "x" * 1025))
    assert gt.skill_faults("a-skill", SKILL.replace('description: "Use when x."\n', ""))
    assert gt.skill_faults(
        "a-skill", SKILL.replace('paths: "a/**, b.toml"', "paths: []")
    )
    assert gt.skill_faults("a-skill", "# no front matter\n")


# ---- agentsAndRolesAreMachineReadable -----------------------------------------------------


def machine_readable_faults(files, skills):
    """files: {path: text} of the charters (kind charter) and roles."""
    return [
        f"{p}: {f}"
        for p, t in sorted(files.items())
        for f in gt.agent_faults(p, t, skills)
    ]


def test_agents_and_roles_are_machine_readable():
    skills = set(source_skills())
    files = {}
    for directory in ("agents", "roles"):
        for p in sorted((ROOT / directory).glob("*.md")):
            text = p.read_text()
            if directory == "roles" or gt.kind_of(text) == "charter":
                files[p.stem] = text
    assert {"author", "reviewer", "platform", "product"} <= set(files)
    assert not machine_readable_faults(files, skills)
    for stem, text in files.items():
        fields = gt.parse(text)[0]
        if fields["model-class"] == "judge":
            assert "edit" not in fields["tools"], stem


def test_agents_and_roles_are_machine_readable_detects_violation():
    skills = {"a-skill"}
    assert machine_readable_faults({"judge": ROLE, "team": CHARTER}, skills) == []
    assert machine_readable_faults(
        {"judge": ROLE.replace("  - shell", "  - edit")}, skills
    )
    assert machine_readable_faults(
        {"judge": ROLE.replace("  - shell", "  - fly")}, skills
    )
    assert machine_readable_faults(
        {"judge": ROLE.replace("model-class: judge\n", "")}, skills
    )
    assert machine_readable_faults(
        {"judge": ROLE.replace("judge\ntools", "boss\ntools")}, skills
    )
    assert machine_readable_faults(
        {"judge": ROLE.replace("- a-skill", "- gone")}, skills
    )
    assert machine_readable_faults({"other": ROLE}, skills)
    assert machine_readable_faults({"judge": "# none\n"}, skills)


# ---- generatedFilesEqualTheGeneratorsOutput -------------------------------------------------


def test_generated_files_equal_the_generators_output():
    # The monorepo root holds the one `.claude/`, generated from shared/ and every folder's skills.
    folders = gt.folder_skill_directories(ROOT.parent, ROOT)
    assert gt.check(ROOT.parent, ROOT, folders) == []
    assert "@AGENTS.md" in (ROOT.parent / "CLAUDE.md").read_text().split()


def test_generated_files_equal_the_generators_output_detects_violation(tmp_path):
    gt.write(tmp_path, ROOT)
    assert gt.check(tmp_path, ROOT) == []
    skill = tmp_path / ".claude" / "skills" / "naming" / "SKILL.md"
    skill.write_text(skill.read_text() + "edited by hand\n")
    assert any("naming/SKILL.md" in f for f in gt.check(tmp_path, ROOT))
    skill.unlink()
    assert any("missing" in f for f in gt.check(tmp_path, ROOT))
    gt.write(tmp_path, ROOT)
    (tmp_path / ".claude" / "agents" / "gone.md").write_text(
        gt.MARKER.format(source="roles/gone.md") + "\n"
    )
    assert any("gone.md" in f for f in gt.check(tmp_path, ROOT))
    (tmp_path / ".claude" / "agents" / "gone.md").unlink()
    (tmp_path / ".claude" / "agents" / "mine.md").write_text("hand-written\n")
    assert gt.check(tmp_path, ROOT) == []
    (tmp_path / "CLAUDE.md").write_text("nothing\n")
    assert gt.check(tmp_path, ROOT)
    result = subprocess.run(
        [
            sys.executable,
            "-I",
            str(ROOT / "mise-tasks/generate/generate_tool.py"),
            "check",
            "--root",
            str(tmp_path),
        ],
        check=False,
        capture_output=True,
        text=True,
    )
    assert result.returncode != 0
    assert "CLAUDE.md" in result.stderr


# ---- generatorMapsSourcesToTheAgentTool --------------------------------------------------------


def mapping_faults(output):
    """Faults of the output generated from SKILL, ROLE and CHARTER."""
    faults = []
    skill = output.get(".claude/skills/a-skill/SKILL.md", "")
    fields = (gt.parse(skill) or ({},))[0]
    if fields.get("paths") != ["a/**", "b.toml"]:
        faults.append("paths are not lifted to a list")
    if "paths" in fields.get("metadata", {}):
        faults.append("paths stay in metadata")
    if fields.get("metadata", {}).get("family") != "organization":
        faults.append("family is lost")
    rule = gt.parse(output.get(".claude/rules/a-skill.md", "")) or ({}, "")
    if rule[0].get("paths") != ["a/**", "b.toml"] or "# A skill" not in rule[1]:
        faults.append("no rule for a skill with paths")
    judge = (gt.parse(output.get(".claude/agents/judge.md", "")) or ({},))[0]
    if judge.get("tools") != "Read, Grep, Glob, Bash":
        faults.append(f"tools of the judge are {judge.get('tools')!r}")
    if judge.get("model") != "sonnet":
        faults.append("model of the judge is not sonnet")
    team = (gt.parse(output.get(".claude/agents/team.md", "")) or ({},))[0]
    if team.get("tools") != "Read, Edit, Write, WebFetch, WebSearch":
        faults.append(f"tools of the team are {team.get('tools')!r}")
    if set(team) & {"kind", "model-class", "status", "skills"}:
        faults.append("a neutral field leaks into the agent file")
    return faults


def sample_output():
    return gt.generate({"a-skill": SKILL}, {"team": CHARTER}, {"judge": ROLE}, {})


def test_generator_maps_sources_to_the_agent_tool(tmp_path):
    # The skills of every folder's own `skills/` are read too; a name held twice is refused.
    for place in ("one", "two"):
        directory = tmp_path / place / "a-skill"
        directory.mkdir(parents=True)
        (directory / "SKILL.md").write_text(SKILL)
    sources = gt.read_sources(ROOT, [tmp_path / "one"])
    assert "a-skill" in sources[0] and "naming" in sources[0]
    try:
        gt.read_sources(ROOT, [tmp_path / "one", tmp_path / "two"])
    except ValueError as error:
        assert "more than one" in str(error)
    else:
        raise AssertionError("a skill held by two directories is accepted")
    output = sample_output()
    assert mapping_faults(output) == []
    real = gt.generate(*gt.read_sources(ROOT))
    assert {p for p in real if p.startswith(".claude/agents/")} == {
        f".claude/agents/{n}.md" for n in ("author", "reviewer", "platform", "product")
    }
    assert (
        gt.generate({"a-skill": SKILL}, {}, {}, {"a-skill/references/x.md": "x\n"})[
            ".claude/skills/a-skill/references/x.md"
        ]
        == "x\n"
    )
    bare = SKILL.replace('  paths: "a/**, b.toml"\n', '  paths: ""\n')
    assert ".claude/rules/a-skill.md" not in gt.generate({"a-skill": bare}, {}, {}, {})
    (tmp_path / "CLAUDE.md").write_text("mine\n@AGENTS.md\n")
    gt.write(tmp_path, ROOT)
    assert (tmp_path / "CLAUDE.md").read_text() == "mine\n@AGENTS.md\n"
    assert gt.generate({"a-skill": SKILL}, {}, {}, {}) == gt.generate(
        {"a-skill": SKILL}, {}, {}, {}
    )


def test_generator_maps_sources_to_the_agent_tool_detects_violation():
    output = sample_output()
    judge = ".claude/agents/judge.md"
    assert mapping_faults(
        {**output, judge: output[judge].replace("Bash", "Bash, Edit")}
    )
    assert mapping_faults({**output, judge: output[judge].replace("sonnet", "opus")})
    assert mapping_faults({k: v for k, v in output.items() if "rules" not in k})
    skill = ".claude/skills/a-skill/SKILL.md"
    assert mapping_faults({**output, skill: SKILL})
    assert mapping_faults({})
    refused = [
        ({"a-skill": SKILL.replace("name: a-skill", "name: other")}, {}, {}, {}),
        (
            {"a-skill": SKILL},
            {},
            {"coordinator": ROLE.replace("judge", "coordinator")},
            {},
        ),
        ({"a-skill": SKILL + "\nAsk the coordinator.\n"}, {}, {}, {}),
        ({"a-skill": SKILL}, {}, {}, {"a-skill/references/x.md": "the Implementer\n"}),
    ]
    for sources in refused:
        try:
            gt.generate(*sources)
        except ValueError:
            continue
        raise AssertionError("a source with a fault was generated")
