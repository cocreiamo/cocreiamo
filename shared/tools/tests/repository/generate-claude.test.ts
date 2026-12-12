// The skills in the open format and the files generated from the neutral sources. Skills follow the
// Agent Skills specification (agentskills.io/specification); agents and roles carry machine-readable
// front matter; `mise run generate` writes what Claude Code reads and `mise run generate:check`
// finds any difference. Each check is a function of its inputs; its companion feeds it a
// deliberately wrong input.
import { commandRunner } from "../../../core/src/process.ts";
import { KEEP_LINKS, STORE_ENV } from "../helpers/keep-links.ts";
import {
    existsSync,
    readdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import {
    agentFaults,
    check,
    folderSkillDirectories,
    generate,
    kindOf,
    marker,
    parse,
    readSources,
    skillFaults,
    SourceFaults,
    type Sources,
    write,
} from "../../src/lib/generate-claude.ts";
import { scratch, write as put } from "../helpers/scratch-repo.ts";

const SHARED = resolve(import.meta.dirname, "../../..");
const ENTRY = join(SHARED, "tools/src/bin/generate-claude.ts");

const SKILL =
    '---\nname: a-skill\ndescription: "Use when x."\nmetadata:\n  family: organization\n' +
    '  paths: "a/**, b.toml"\n---\n\n# A skill\n\nBody.\n';
const ROLE =
    '---\nname: judge\ndescription: "Reads."\nkind: role\nmodel-class: judge\ntools:\n' +
    "  - read\n  - search\n  - shell\nskills:\n  - a-skill\n---\n\n# Judge\n\nText.\n";
const CHARTER =
    '---\nname: team\ndescription: "Owns."\nkind: charter\nstatus: draft\n' +
    "model-class: author\ntools:\n  - read\n  - edit\n  - web\n---\n\n# Team\n\nText.\n";

function sourceSkills(): Record<string, string> {
    const found: Record<string, string> = {};
    for (const name of readdirSync(join(SHARED, "skills")).toSorted()) {
        const file = join(SHARED, "skills", name, "SKILL.md");
        if (existsSync(file)) found[name] = readFileSync(file, "utf8");
    }
    return found;
}

function sources(changes: Partial<Sources>): Sources {
    return { skills: {}, agents: {}, roles: {}, other: {}, ...changes };
}

function fieldsOf(text: string | undefined): Record<string, unknown> {
    return parse(text ?? "")?.fields ?? {};
}

// ---- skillsFollowTheOpenFormat ------------------------------------------------------------

/** `directories`: names of everything inside skills/; `skills`: the text of SKILL.md by directory. */
function openFormatFaults(
    directories: string[],
    skills: Record<string, string>,
): string[] {
    const faults = directories
        .filter((directory) => !(directory in skills))
        .map(
            (directory) => `skills/${directory}: not a directory with SKILL.md`,
        );
    for (const [name, text] of Object.entries(skills).toSorted(([a], [b]) =>
        a < b ? -1 : 1,
    ))
        faults.push(
            ...skillFaults(name, text).map(
                (fault) => `skills/${name}: ${fault}`,
            ),
        );
    return faults;
}

verifies(
    "skillsFollowTheOpenFormat",
    () => {
        const skills = sourceSkills();
        expect(Object.keys(skills).length, "no skill found").toBeGreaterThan(0);
        const inside = readdirSync(join(SHARED, "skills"));
        expect(openFormatFaults(inside, skills)).toEqual([]);
    },
    () => {
        expect(openFormatFaults(["a-skill"], { "a-skill": SKILL })).toEqual([]);
        expect(
            openFormatFaults(["a-skill", "loose.md"], { "a-skill": SKILL }),
        ).not.toEqual([]);
        const extra = SKILL.replace(
            "metadata:",
            "family: organization\nmetadata:",
        );
        expect(openFormatFaults(["a-skill"], { "a-skill": extra })).not.toEqual(
            [],
        );
        expect(openFormatFaults(["other"], { other: SKILL })).not.toEqual([]);
        expect(
            skillFaults("A-skill", SKILL.replaceAll("a-skill", "A-skill")),
        ).not.toEqual([]);
        expect(
            skillFaults("a--skill", SKILL.replaceAll("a-skill", "a--skill")),
        ).not.toEqual([]);
        expect(
            skillFaults(
                "a-skill",
                SKILL.replace("Use when x.", "x".repeat(1025)),
            ),
        ).not.toEqual([]);
        expect(
            skillFaults(
                "a-skill",
                SKILL.replace('description: "Use when x."\n', ""),
            ),
        ).not.toEqual([]);
        expect(
            skillFaults(
                "a-skill",
                SKILL.replace('paths: "a/**, b.toml"', "paths: []"),
            ),
        ).not.toEqual([]);
        expect(skillFaults("a-skill", "# no front matter\n")).not.toEqual([]);
    },
);

// ---- agentsAndRolesAreMachineReadable -----------------------------------------------------

/** `files`: the text by file name of the charters (kind charter) and roles. */
function machineReadableFaults(
    files: Record<string, string>,
    skills: Set<string>,
): string[] {
    return Object.entries(files)
        .toSorted(([a], [b]) => (a < b ? -1 : 1))
        .flatMap(([path, text]) =>
            agentFaults(path, text, skills).map((fault) => `${path}: ${fault}`),
        );
}

verifies(
    "agentsAndRolesAreMachineReadable",
    () => {
        const skills = new Set(Object.keys(sourceSkills()));
        const files: Record<string, string> = {};
        for (const directory of ["agents", "roles"]) {
            for (const name of readdirSync(
                join(SHARED, directory),
            ).toSorted()) {
                if (!name.endsWith(".md")) continue;
                const text = readFileSync(
                    join(SHARED, directory, name),
                    "utf8",
                );
                if (directory === "roles" || kindOf(text) === "charter")
                    files[name.slice(0, -3)] = text;
            }
        }
        for (const expected of ["author", "reviewer", "platform", "product"])
            expect(Object.keys(files)).toContain(expected);
        expect(machineReadableFaults(files, skills)).toEqual([]);
        for (const [stem, text] of Object.entries(files)) {
            const fields = fieldsOf(text);
            if (fields["model-class"] === "judge")
                expect(fields["tools"], stem).not.toContain("edit");
        }
    },
    () => {
        const skills = new Set(["a-skill"]);
        expect(
            machineReadableFaults({ judge: ROLE, team: CHARTER }, skills),
        ).toEqual([]);
        const wrong = (change: string): string[] =>
            machineReadableFaults({ judge: change }, skills);
        expect(wrong(ROLE.replace("  - shell", "  - edit"))).not.toEqual([]);
        expect(wrong(ROLE.replace("  - shell", "  - fly"))).not.toEqual([]);
        expect(wrong(ROLE.replace("model-class: judge\n", ""))).not.toEqual([]);
        expect(wrong(ROLE.replace("judge\ntools", "boss\ntools"))).not.toEqual(
            [],
        );
        expect(wrong(ROLE.replace("- a-skill", "- gone"))).not.toEqual([]);
        expect(machineReadableFaults({ other: ROLE }, skills)).not.toEqual([]);
        expect(wrong("# none\n")).not.toEqual([]);
    },
);

// ---- generatedFilesEqualTheGeneratorsOutput -------------------------------------------------

verifies(
    "generatedFilesEqualTheGeneratorsOutput",
    () => {
        // The monorepo root holds the one `.claude/`, generated from shared/ and every folder's skills.
        const root = resolve(SHARED, "..");
        const folders = folderSkillDirectories(root, SHARED);
        expect(check(root, SHARED, folders)).toEqual([]);
        expect(
            readFileSync(join(root, "CLAUDE.md"), "utf8").split(/\s+/),
        ).toContain("@AGENTS.md");
    },
    () => {
        const tmp = scratch();
        write(tmp, SHARED);
        expect(check(tmp, SHARED)).toEqual([]);
        const skill = join(tmp, ".claude", "skills", "naming", "SKILL.md");
        writeFileSync(skill, `${readFileSync(skill, "utf8")}edited by hand\n`);
        expect(
            check(tmp, SHARED).some((fault) =>
                fault.includes("naming/SKILL.md"),
            ),
        ).toBe(true);
        rmSync(skill);
        expect(
            check(tmp, SHARED).some((fault) => fault.includes("missing")),
        ).toBe(true);
        write(tmp, SHARED);
        const gone = join(tmp, ".claude", "agents", "gone.md");
        writeFileSync(gone, `${marker("roles/gone.md")}\n`);
        expect(
            check(tmp, SHARED).some((fault) => fault.includes("gone.md")),
        ).toBe(true);
        rmSync(gone);
        writeFileSync(
            join(tmp, ".claude", "agents", "mine.md"),
            "hand-written\n",
        );
        expect(check(tmp, SHARED)).toEqual([]);
        writeFileSync(join(tmp, "CLAUDE.md"), "nothing\n");
        expect(check(tmp, SHARED)).not.toEqual([]);
        const result = commandRunner.run(
            process.execPath,
            [...KEEP_LINKS, ENTRY, "check", "--root", tmp],
            { env: { ...process.env, ...STORE_ENV } },
        );
        expect(result.status).not.toBe(0);
        expect(result.stderr).toContain("CLAUDE.md");
    },
);

// ---- generatorMapsSourcesToTheAgentTool --------------------------------------------------------

/** Faults of the output generated from SKILL, ROLE and CHARTER. */
function mappingFaults(output: Record<string, string>): string[] {
    const faults: string[] = [];
    const skill = fieldsOf(output[".claude/skills/a-skill/SKILL.md"]);
    if (JSON.stringify(skill["paths"]) !== JSON.stringify(["a/**", "b.toml"]))
        faults.push("paths are not lifted to a list");
    const metadata = (skill["metadata"] ?? {}) as Record<string, string>;
    if ("paths" in metadata) faults.push("paths stay in metadata");
    if (metadata["family"] !== "organization") faults.push("family is lost");
    const rule = parse(output[".claude/rules/a-skill.md"] ?? "");
    if (
        JSON.stringify(rule?.fields["paths"]) !==
            JSON.stringify(["a/**", "b.toml"]) ||
        !(rule?.body ?? "").includes("# A skill")
    )
        faults.push("no rule for a skill with paths");
    const judge = fieldsOf(output[".claude/agents/judge.md"]);
    if (judge["tools"] !== "Read, Grep, Glob, Bash")
        faults.push(`tools of the judge are ${JSON.stringify(judge["tools"])}`);
    if (judge["model"] !== "sonnet")
        faults.push("model of the judge is not sonnet");
    const team = fieldsOf(output[".claude/agents/team.md"]);
    if (team["tools"] !== "Read, Edit, Write, WebFetch, WebSearch")
        faults.push(`tools of the team are ${JSON.stringify(team["tools"])}`);
    if (["kind", "model-class", "status", "skills"].some((key) => key in team))
        faults.push("a neutral field leaks into the agent file");
    return faults;
}

function sampleOutput(): Record<string, string> {
    return generate(
        sources({
            skills: { "a-skill": SKILL },
            agents: { team: CHARTER },
            roles: { judge: ROLE },
        }),
    );
}

function refused(source: Sources): boolean {
    try {
        generate(source);
    } catch (error) {
        return error instanceof SourceFaults;
    }
    return false;
}

verifies(
    "generatorMapsSourcesToTheAgentTool",
    () => {
        // The skills of every folder's own `skills/` are read too; a name held twice is refused.
        const tmp = scratch();
        for (const place of ["one", "two"])
            put(tmp, `${place}/a-skill/SKILL.md`, SKILL);
        const read = readSources(SHARED, [join(tmp, "one")]);
        expect(Object.keys(read.skills)).toContain("a-skill");
        expect(Object.keys(read.skills)).toContain("naming");
        expect(() =>
            readSources(SHARED, [join(tmp, "one"), join(tmp, "two")]),
        ).toThrow(/more than one/);
        const output = sampleOutput();
        expect(mappingFaults(output)).toEqual([]);
        const real = generate(readSources(SHARED));
        expect(
            Object.keys(real)
                .filter((path) => path.startsWith(".claude/agents/"))
                .toSorted(),
        ).toEqual(
            ["author", "reviewer", "platform", "product"]
                .toSorted()
                .map((name) => `.claude/agents/${name}.md`),
        );
        expect(
            generate(
                sources({
                    skills: { "a-skill": SKILL },
                    other: { "a-skill/references/x.md": "x\n" },
                }),
            )[".claude/skills/a-skill/references/x.md"],
        ).toBe("x\n");
        const bare = SKILL.replace(
            '  paths: "a/**, b.toml"\n',
            '  paths: ""\n',
        );
        expect(
            generate(sources({ skills: { "a-skill": bare } })),
        ).not.toHaveProperty([".claude/rules/a-skill.md"]);
        put(tmp, "CLAUDE.md", "mine\n@AGENTS.md\n");
        write(tmp, SHARED);
        expect(readFileSync(join(tmp, "CLAUDE.md"), "utf8")).toBe(
            "mine\n@AGENTS.md\n",
        );
        const one = sources({ skills: { "a-skill": SKILL } });
        expect(generate(one)).toEqual(generate(one));
    },
    () => {
        const output = sampleOutput();
        const judge = ".claude/agents/judge.md";
        const judgeText = output[judge] ?? "";
        expect(
            mappingFaults({
                ...output,
                [judge]: judgeText.replace("Bash", "Bash, Edit"),
            }),
        ).not.toEqual([]);
        expect(
            mappingFaults({
                ...output,
                [judge]: judgeText.replace("sonnet", "opus"),
            }),
        ).not.toEqual([]);
        expect(
            mappingFaults(
                Object.fromEntries(
                    Object.entries(output).filter(
                        ([path]) => !path.includes("rules"),
                    ),
                ),
            ),
        ).not.toEqual([]);
        expect(
            mappingFaults({
                ...output,
                ".claude/skills/a-skill/SKILL.md": SKILL,
            }),
        ).not.toEqual([]);
        expect(mappingFaults({})).not.toEqual([]);
        const wrong: Sources[] = [
            sources({
                skills: {
                    "a-skill": SKILL.replace("name: a-skill", "name: other"),
                },
            }),
            sources({
                skills: { "a-skill": SKILL },
                roles: { coordinator: ROLE.replaceAll("judge", "coordinator") },
            }),
            sources({
                skills: { "a-skill": `${SKILL}\nAsk the coordinator.\n` },
            }),
            sources({
                skills: { "a-skill": SKILL },
                other: { "a-skill/references/x.md": "the Implementer\n" },
            }),
        ];
        for (const source of wrong)
            expect(refused(source), "a source with a fault was generated").toBe(
                true,
            );
    },
);

test("a skill that two directories hold is named once in the fault", () => {
    const tmp = scratch();
    for (const place of ["one", "two"])
        put(tmp, `${place}/a-skill/SKILL.md`, SKILL);
    expect(() =>
        readSources(SHARED, [join(tmp, "one"), join(tmp, "two")]),
    ).toThrow("skill a-skill is in more than one skills directory");
});
