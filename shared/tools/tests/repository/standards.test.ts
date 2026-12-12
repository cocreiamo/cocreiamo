// The standards of the organization: the core, the skills and charters, the learnings register and the
// review at each promotion. R15 to R27. The quality of a standard (one fact one home, a rule that says
// what and why) is judged by the review of a model (skills/reviewing-standards/SKILL.md), not here;
// these are the checks that can be deterministic.
//
// The decisions, the learnings and the review reports are in cocreiamo/architecture, which runs these
// checks from its `shared/` pointer with RECORDS_ROOT set to its own root (its `mise run
// records:check`). Here, without it, the checks of the records skip.
import {
    existsSync,
    mkdirSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, relative, resolve } from "node:path";

import { describe, expect, test, vi } from "vitest";

import { capture } from "../../../core/src/index.ts";
import { frontMatter, textOf } from "../../src/lib/front-matter.ts";
import type { Fields } from "../../src/lib/front-matter.ts";
import {
    ALTERNATIVES_FROM,
    AWAITING,
    DOOR_IDS,
    POSTMORTEM_FIELDS,
    SKILL_SECTIONS,
    authorisationFaults,
    authorisedDoors,
    charterFaults,
    closedIncidentFaults,
    coreLineFaults,
    coreSizeAlerts,
    decisionFaults,
    doorFaults,
    doorMatches,
    endpointOf,
    ghApiCalls,
    idFaults,
    kindedFaults,
    learningFaults,
    postmortemFaults,
    profileFaults,
    readDoors,
    reportFaults,
    shellSplit,
    skillFaults,
    staleFaults,
    timeoutFaults,
    unauthorised,
} from "../../src/lib/standards.ts";
import type { Door } from "../../src/lib/standards.ts";
import { countOf, readThreshold } from "../../src/lib/thresholds.ts";
import { pair } from "../helpers/pair.ts";

const ROOT = resolve(import.meta.dirname, "../../..");
const MONOREPO = resolve(ROOT, "..");
const RECORDS = process.env["RECORDS_ROOT"];
const WORK_ROOT = RECORDS === undefined ? undefined : resolve(RECORDS);

/** A test of the records of cocreiamo/architecture: skipped where they are not (set RECORDS_ROOT). */
const recordsTest = RECORDS === undefined ? test.skip : test;

function records(): string {
    if (WORK_ROOT === undefined) throw new Error("set RECORDS_ROOT");
    return WORK_ROOT;
}

function read(path: string): string {
    return readFileSync(path, "utf8");
}

function fieldsOf(path: string): Fields | null {
    return frontMatter(read(path));
}

function markdownIn(directory: string): string[] {
    return existsSync(directory)
        ? readdirSync(directory)
              .filter((name) => name.endsWith(".md"))
              .toSorted()
              .map((name) => join(directory, name))
        : [];
}

function stem(path: string): string {
    return path.slice(path.lastIndexOf("/") + 1).replace(/\.md$/, "");
}

function limit(requirement: string, name: string): number {
    return countOf(
        readThreshold(join(ROOT, "requirements"), requirement, name),
        name,
    );
}

const CORE = join(ROOT, "agents", "core.md");
const FOUNDER = join(ROOT, "agents", "founder.md");
const AGENTS = join(ROOT, "AGENTS.md");

// ---- R15: the core stays within its budget -----------------------------------------

describe("R15", () => {
    test("test_R15_core_within_budget", () => {
        const alerts = [
            ...coreSizeAlerts(
                readFileSync(CORE).length,
                limit("R15", "maxCoreBytes"),
            ).map((a) => `agents/core.md: ${a}`),
            ...coreSizeAlerts(
                readFileSync(AGENTS).length,
                limit("R15", "maxAgentsBytes"),
            ).map((a) => `AGENTS.md: ${a}`),
        ];
        // An alert, never a failure: the signal is the warning.
        for (const alert of alerts)
            process.emitWarning(
                `always-loaded context over its threshold: ${alert}`,
            );
    });

    test("test_R15_core_within_budget_detects_violation", () => {
        expect(coreSizeAlerts(10, 10)).toEqual([]);
        expect(coreSizeAlerts(11, 10)).not.toEqual([]);
        const warning = vi
            .spyOn(process, "emitWarning")
            .mockImplementation(() => undefined);
        process.emitWarning("always-loaded context over its threshold");
        expect(warning).toHaveBeenCalledTimes(1);
        warning.mockRestore();
    });
});

// ---- R16: every core line names what enforces it -----------------------------------

pair(
    "test_R16_core_lines_name_enforcer",
    () => {
        expect(
            coreLineFaults(read(CORE), limit("R16", "maxCoreLineBytes")),
        ).toEqual([]);
    },
    () => {
        const good = "- A rule. (enforced: check, brief)\n";
        expect(coreLineFaults(good, 100)).toEqual([]);
        expect(coreLineFaults(good, 10)).not.toEqual([]);
        expect(coreLineFaults("- A rule.\n", 100)).not.toEqual([]);
        expect(coreLineFaults("- A rule. (enforced: hope)\n", 100)).not.toEqual(
            [],
        );
        expect(coreLineFaults("No rule here.\n", 100)).not.toEqual([]);
    },
);

// ---- R17, R18, R20: the learnings register -----------------------------------------

function register(): Map<string, Fields | null> {
    return new Map(
        markdownIn(join(records(), "learnings")).map((path) => [
            stem(path),
            fieldsOf(path),
        ]),
    );
}

const GOOD_LEARNING: Fields = {
    id: "2026-01-01-x",
    date: "2026-01-01",
    observed_by: "author",
    observed: "o",
    evidence: ["e"],
    proposed_home: "skill: x",
    status: "captured",
};

describe("R17", () => {
    recordsTest("test_R17_learnings_well_formed", () => {
        const template = fieldsOf(
            join(ROOT, "references", "templates", "learning.md"),
        );
        const faults = learningFaults(template).map((f) => `template: ${f}`);
        for (const [name, fields] of register())
            faults.push(...learningFaults(fields).map((f) => `${name}: ${f}`));
        expect(faults).toEqual([]);
    });

    test("test_R17_learnings_well_formed_detects_violation", () => {
        const good = GOOD_LEARNING;
        expect(learningFaults(good)).toEqual([]);
        expect(learningFaults(null)).not.toEqual([]);
        const text = '---\na: b\nl:\n  - "x"\n  - y\ne: []\n---\nbody\n';
        expect(frontMatter(text)).toEqual({ a: "b", l: ["x", "y"], e: [] });
        expect(frontMatter("no front matter")).toBeNull();
        expect(learningFaults({ ...good, evidence: [] })).not.toEqual([]);
        expect(learningFaults({ ...good, date: "yesterday" })).not.toEqual([]);
        expect(
            learningFaults({ ...good, observed_by: "Some Person" }),
        ).not.toEqual([]);
        expect(
            learningFaults({ ...good, proposed_home: "memory" }),
        ).not.toEqual([]);
        expect(
            learningFaults({ ...good, proposed_home: "register: a line" }),
        ).toEqual([]);
        expect(learningFaults({ ...good, status: "done" })).not.toEqual([]);
        expect(
            learningFaults({ ...good, status: "promoted to x at nowhere" }),
        ).not.toEqual([]);
        expect(
            learningFaults({ ...good, status: "promoted to x.md at abc1234" }),
        ).toEqual([]);
        expect(
            learningFaults({ ...good, status: "promoted to x.md at #12" }),
        ).toEqual([]);
        const qualified = "promoted to org/repo/naming.toml at #12";
        expect(learningFaults({ ...good, status: qualified })).toEqual([]);
        expect(
            learningFaults({ ...good, status: "promoted to x.md at #" }),
        ).not.toEqual([]);
        expect(
            learningFaults({ ...good, status: "rejected: not general" }),
        ).toEqual([]);
        expect(learningFaults({ ...good, status: "rejected: " })).not.toEqual(
            [],
        );
    });
});

describe("R18", () => {
    recordsTest("test_R18_learning_ids_unique", () => {
        const entries = [...register()].map(
            ([name, fields]) => [name, textOf(fields, "id")] as const,
        );
        expect(idFaults(entries)).toEqual([]);
    });

    test("test_R18_learning_ids_unique_detects_violation", () => {
        expect(
            idFaults([
                ["a", "a"],
                ["b", "b"],
            ]),
        ).toEqual([]);
        expect(idFaults([["a", "b"]])).not.toEqual([]);
        expect(
            idFaults([
                ["a", "a"],
                ["b", "a"],
            ]),
        ).not.toEqual([]);
    });
});

describe("R20", () => {
    recordsTest("test_R20_learnings_not_stale", () => {
        const entries = new Map<string, readonly [string, string]>();
        for (const [name, fields] of register()) {
            if (fields === null) continue;
            entries.set(name, [
                textOf(fields, "date") ?? "",
                textOf(fields, "status") ?? "",
            ]);
        }
        const reports = markdownIn(
            join(records(), "compliance", "reviews"),
        ).map((path) => textOf(fieldsOf(path), "date") ?? "");
        expect(
            staleFaults(
                entries,
                reports,
                limit("R20", "maxPromotionsCaptured"),
            ),
        ).toEqual([]);
    });

    test("test_R20_learnings_not_stale_detects_violation", () => {
        const captured = new Map<string, readonly [string, string]>([
            ["a", ["2026-01-01", "captured"]],
        ]);
        const reports = ["2026-02-01", "2026-03-01", "2026-04-01"];
        expect(staleFaults(captured, reports.slice(0, 2), 2)).toEqual([]);
        expect(staleFaults(captured, reports, 2)).not.toEqual([]);
        const rejected = new Map<string, readonly [string, string]>([
            ["a", ["2026-01-01", "rejected: x"]],
        ]);
        expect(staleFaults(rejected, reports, 2)).toEqual([]);
        expect(
            staleFaults(captured, Array(5).fill("2025-12-01") as string[], 2),
        ).toEqual([]);
    });
});

// ---- R19: a review report for every promotion --------------------------------------

function gitLines(...args: string[]): string[] {
    return capture("git", args, { cwd: ROOT })
        .split("\n")
        .filter((line) => line !== "");
}

describe("R19", () => {
    recordsTest("test_R19_review_report_per_promotion", () => {
        // A promotion is a version tag. Without one (no promotion yet, or a clone without tags)
        // nothing is required: Unverified against a real promotion.
        const promotions = new Map(
            gitLines("tag", "--list", "v*").map((tag) => [
                tag,
                new Set(gitLines("ls-tree", "-r", "--name-only", tag)),
            ]),
        );
        const reports = new Map<string, ReadonlySet<string>>();
        for (const path of markdownIn(
            join(records(), "compliance", "reviews"),
        )) {
            const fields = fieldsOf(path);
            const reviewed = fields?.["reviewed"];
            reports.set(
                textOf(fields, "promotion") ?? "",
                new Set(Array.isArray(reviewed) ? (reviewed as string[]) : []),
            );
        }
        expect(reportFaults(promotions, reports)).toEqual([]);
    });

    test("test_R19_review_report_per_promotion_detects_violation", () => {
        const tree = new Set(["skills/a/SKILL.md", "docs/x.md"]);
        const promotions = new Map([["v1", tree]]);
        const none = new Map<string, ReadonlySet<string>>();
        expect(
            reportFaults(
                promotions,
                new Map([["v1", new Set(["skills/a/SKILL.md"])]]),
            ),
        ).toEqual([]);
        expect(reportFaults(promotions, none)).not.toEqual([]);
        expect(
            reportFaults(promotions, new Map([["v1", new Set<string>()]])),
        ).not.toEqual([]);
        expect(reportFaults(new Map(), none)).toEqual([]);
    });
});

// ---- R21: skills and charters ------------------------------------------------------

const GOOD_SKILL = `---\nname: s\ndescription: d\nmetadata:\n  family: organization\n  paths: x\n---\n${SKILL_SECTIONS.map((h) => `${h}\n`).join("\n")}`;
const GOOD_CHARTER =
    "---\nname: c\ndescription: d\nkind: charter\nstatus: draft\nmodel-class: author\ntools:\n  - read\n---\n";

describe("R21", () => {
    test("test_R21_standards_files_well_formed", () => {
        const faults: string[] = [];
        for (const name of readdirSync(join(ROOT, "skills")).toSorted()) {
            const path = join(ROOT, "skills", name, "SKILL.md");
            if (!existsSync(path)) continue;
            faults.push(
                ...skillFaults(name, read(path)).map((f) => `${name}: ${f}`),
            );
        }
        for (const path of markdownIn(join(ROOT, "agents"))) {
            if (["core", "founder", "agent-model"].includes(stem(path)))
                continue;
            faults.push(
                ...charterFaults(stem(path), read(path)).map(
                    (f) => `${stem(path)}.md: ${f}`,
                ),
            );
        }
        for (const [directory, kind] of [
            ["roles", "role"],
            ["environments", "environment"],
        ] as const) {
            for (const path of markdownIn(join(ROOT, directory))) {
                faults.push(
                    ...kindedFaults(stem(path), read(path), kind).map(
                        (f) => `${directory}/${stem(path)}.md: ${f}`,
                    ),
                );
            }
        }
        faults.push(
            ...kindedFaults(
                "agent-model",
                read(join(ROOT, "agents", "agent-model.md")),
                "model",
            ).map((f) => `agent-model.md: ${f}`),
            ...kindedFaults("founder", read(FOUNDER), "principal").map(
                (f) => `founder.md: ${f}`,
            ),
        );
        expect(faults).toEqual([]);
    });

    test("test_R21_standards_files_well_formed_detects_violation", () => {
        expect(skillFaults("s", GOOD_SKILL)).toEqual([]);
        expect(
            skillFaults("s", GOOD_SKILL.replace("  paths: x\n", "")),
        ).not.toEqual([]);
        expect(skillFaults("s", "# no front matter\n")).not.toEqual([]);
        expect(
            skillFaults("s", GOOD_SKILL.replace("## Rules\n", "")),
        ).not.toEqual([]);
        expect(
            skillFaults("s", GOOD_SKILL.replace("organization", "product")),
        ).not.toEqual([]);
        const technology = GOOD_SKILL.replace("organization", "technology");
        expect(skillFaults("s", technology)).not.toEqual([]);
        expect(
            skillFaults(
                "using-s",
                GOOD_SKILL.replace("name: s", "name: using-s"),
            ),
        ).not.toEqual([]);
        const sourced = `${technology.replace("name: s", "name: using-s")}\n## Sources\n\n- https://example.org/a: what it covers. Read 2026-12-09, s version 1.2.3.\n`;
        expect(skillFaults("using-s", sourced)).toEqual([]);
        expect(
            skillFaults(
                "using-s",
                technology.replace("name: s", "name: using-s"),
            ),
        ).not.toEqual([]);
        expect(
            skillFaults(
                "using-s",
                sourced.replace("Read 2026-12-09", "Read today"),
            ),
        ).not.toEqual([]);
        expect(
            skillFaults("using-s", sourced.replace(", s version 1.2.3", "")),
        ).not.toEqual([]);
        expect(
            skillFaults(
                "using-s",
                sourced.replace("- https://example.org/a", "- a"),
            ),
        ).not.toEqual([]);
        expect(
            skillFaults("using-s", sourced.split("- https")[0] ?? ""),
        ).not.toEqual([]);
        expect(skillFaults("s", `${GOOD_SKILL}\n## Sources\n`)).not.toEqual([]);
        expect(
            skillFaults("s", sourced.replace("technology", "organization")),
        ).toEqual([]);
        expect(charterFaults("c", GOOD_CHARTER)).toEqual([]);
        expect(
            charterFaults("c", GOOD_CHARTER.replace("draft", "final")),
        ).not.toEqual([]);
        expect(charterFaults("x", GOOD_CHARTER)).not.toEqual([]);
        const role =
            "---\nname: r\ndescription: d\nkind: role\nmodel-class: author\ntools:\n  - read\n---\n";
        expect(kindedFaults("r", role, "role")).toEqual([]);
        expect(kindedFaults("r", role, "environment")).not.toEqual([]);
        expect(kindedFaults("x", role, "role")).not.toEqual([]);
        expect(kindedFaults("r", "no front matter\n", "role")).not.toEqual([]);
    });
});

// ---- R22: the register of the founder's decisions ----------------------------------

const GOOD_DECISION: Fields = {
    id: "d",
    date: "2026-01-01",
    decided: "x",
    words: "y",
    supersedes: "none",
    applied_in: ["z"],
    recorded_by: "author",
};
const NONE: ReadonlySet<string> = new Set();

function withoutWords(): Fields {
    const { words: _words, ...rule } = GOOD_DECISION as Record<
        string,
        string | string[]
    >;
    return rule;
}

describe("R22", () => {
    recordsTest("test_R22_decisions_well_formed", () => {
        const entries = new Map(
            markdownIn(join(records(), "decisions")).map((path) => [
                stem(path),
                fieldsOf(path),
            ]),
        );
        const template = fieldsOf(
            join(ROOT, "references", "templates", "decision.md"),
        );
        const faults = decisionFaults(
            template,
            textOf(template, "id") ?? "",
            NONE,
        ).map((f) => `template: ${f}`);
        for (const [name, fields] of entries)
            faults.push(
                ...decisionFaults(fields, name, new Set(entries.keys())).map(
                    (f) => `${name}: ${f}`,
                ),
            );
        expect(entries.size, "the register has no decision").toBeGreaterThan(0);
        expect(faults).toEqual([]);
    });

    test("test_R22_decisions_well_formed_detects_violation", () => {
        const good = GOOD_DECISION;
        expect(decisionFaults(good, "d", NONE)).toEqual([]);
        expect(decisionFaults(null, "d", NONE)).not.toEqual([]);
        expect(decisionFaults({ ...good, words: "" }, "d", NONE)).not.toEqual(
            [],
        );
        const rule = withoutWords();
        const own = "the copilot, 2026-11-29, to be reviewed by the founder";
        expect(decisionFaults({ ...rule, source: own }, "d", NONE)).toEqual([]);
        const learned = {
            ...rule,
            source: "learning: 2026-11-29-a-rerun-hid-a-race",
        };
        expect(decisionFaults(learned, "d", NONE)).toEqual([]);
        expect(decisionFaults(rule, "d", NONE)).not.toEqual([]);
        expect(decisionFaults({ ...good, source: own }, "d", NONE)).not.toEqual(
            [],
        );
        expect(
            decisionFaults(
                { ...rule, source: "the founder, said so" },
                "d",
                NONE,
            ),
        ).not.toEqual([]);
        expect(
            decisionFaults(
                { ...rule, source: own, authorises: ["x:y"] },
                "d",
                NONE,
            ),
        ).not.toEqual([]);
        expect(
            decisionFaults({ ...rule, source: own, scope: "all" }, "d", NONE),
        ).not.toEqual([]);
        expect(decisionFaults(good, "other", NONE)).not.toEqual([]);
        expect(
            decisionFaults({ ...good, date: "soon" }, "d", NONE),
        ).not.toEqual([]);
        expect(
            decisionFaults({ ...good, recorded_by: "A Person" }, "d", NONE),
        ).not.toEqual([]);
        expect(
            decisionFaults({ ...good, supersedes: "gone" }, "d", NONE),
        ).not.toEqual([]);
        expect(
            decisionFaults(
                { ...good, supersedes: "old" },
                "d",
                new Set(["old"]),
            ),
        ).toEqual([]);
        expect(
            decisionFaults({ ...good, status: AWAITING }, "d", NONE),
        ).toEqual([]);
        expect(
            decisionFaults({ ...good, status: "done" }, "d", NONE),
        ).not.toEqual([]);
        const later = { ...good, date: ALTERNATIVES_FROM };
        expect(decisionFaults(later, "d", NONE)).not.toEqual([]);
        expect(
            decisionFaults({ ...later, alternatives: [] }, "d", NONE),
        ).not.toEqual([]);
        expect(
            decisionFaults({ ...later, alternatives: "none" }, "d", NONE),
        ).not.toEqual([]);
        expect(
            decisionFaults(
                { ...later, alternatives: ["x: too slow"] },
                "d",
                NONE,
            ),
        ).toEqual([]);
        expect(
            decisionFaults({ ...good, alternatives: [] }, "d", NONE),
        ).not.toEqual([]);
    });
});

// ---- R23: the commit moment cannot exceed its budget -------------------------------

describe("R23", () => {
    test("test_R23_commit_moment_within_budget", () => {
        const threshold = readThreshold(
            join(ROOT, "requirements"),
            "R23",
            "maxCommitMomentSeconds",
        );
        expect(threshold.unit, "the budget is a duration in seconds").toBe("s");
        const workflow = read(join(MONOREPO, ".github", "workflows", "ci.yml"));
        expect(timeoutFaults(workflow, threshold.value)).toEqual([]);
    });

    test("test_R23_commit_moment_within_budget_detects_violation", () => {
        expect(
            timeoutFaults("    with:\n      timeout-minutes: 5\n", 300),
        ).toEqual([]);
        expect(
            timeoutFaults("    with:\n      timeout-minutes: 6\n", 300),
        ).not.toEqual([]);
        expect(
            timeoutFaults("    with:\n      mise-version: 1\n", 300),
        ).not.toEqual([]);
    });
});

// ---- R24, R25: the one-way doors ---------------------------------------------------

const DOORS = join(ROOT, "standards", "one-way-doors.toml");

function loadDoors(): Door[] {
    return readDoors(DOORS, read(DOORS));
}

function filesOf(directory: string, keep: (name: string) => boolean): string[] {
    if (!existsSync(directory)) return [];
    return (
        readdirSync(directory, { recursive: true, withFileTypes: true })
            // In the sandbox of Bazel a declared file is a symbolic link to it.
            .filter(
                (entry) =>
                    (entry.isFile() || entry.isSymbolicLink()) &&
                    keep(entry.name),
            )
            .map((entry) => join(entry.parentPath, entry.name))
            .toSorted()
    );
}

/** The scripts and workflows a door can be passed in: a file of the folder `base` by its path in the folder, a workflow of the root by its path at the root. `base` is the folder of the records (RECORDS_ROOT) when a project runs this check on its own, else this folder. */
function scannedFilesOf(base: string, root: string): Map<string, string> {
    const workflows = filesOf(join(root, ".github", "workflows"), (n) =>
        n.endsWith(".yml"),
    );
    const paths = [
        ...workflows,
        join(base, "mise.toml"),
        ...filesOf(join(base, "mise-tasks"), () => true),
    ].filter((path) => existsSync(path));
    return new Map(
        paths.map((path) => [
            relative(path.startsWith(`${base}/`) ? base : root, path),
            read(path),
        ]),
    );
}

function scannedFiles(): Map<string, string> {
    return WORK_ROOT === undefined
        ? scannedFilesOf(ROOT, MONOREPO)
        : scannedFilesOf(WORK_ROOT, WORK_ROOT);
}

const HISTORY: Door[] = [
    { id: "history", recognise: ["\\bgit push\\b.*--force\\b"] },
];

describe("R24 and R20 run on the records of another project", () => {
    test("the doors are scanned in the folder of the records and not in this folder", () => {
        const folder = mkdtempSync(join(tmpdir(), "records-"));
        mkdirSync(join(folder, "mise-tasks"));
        writeFileSync(join(folder, "mise-tasks", "own"), "git push --force\n");
        const scanned = [...scannedFilesOf(folder, folder).keys()];
        expect(scanned).toEqual(["mise-tasks/own"]);
        expect(scanned.some((path) => path.includes("components"))).toBe(false);
    });

    test("a threshold is read from the text of the models, with no Bazel on the path", () => {
        const before = process.env["PATH"];
        process.env["PATH"] = "";
        try {
            expect(limit("R20", "maxPromotionsCaptured")).toBeGreaterThan(0);
        } finally {
            process.env["PATH"] = before ?? "";
        }
    });
});

describe("R24", () => {
    recordsTest("test_R24_one_way_doors_need_decisions", () => {
        const authorised = authorisedDoors(
            markdownIn(join(records(), "decisions")).map(fieldsOf),
        );
        const matches = doorMatches(loadDoors(), scannedFiles());
        expect(unauthorised(matches, authorised)).toEqual([]);
    });

    test("test_R24_one_way_doors_need_decisions_detects_violation", () => {
        const files = new Map([
            ["w.yml", "run: git push --force origin main\n"],
            ["ok.yml", "run: git push\n"],
        ]);
        const matches = doorMatches(HISTORY, files);
        expect(matches).toEqual([{ door: "history", path: "w.yml" }]);
        expect(unauthorised(matches, new Set())).not.toEqual([]);
        expect(unauthorised(matches, new Set(["history:w.yml"]))).toEqual([]);
        expect(
            doorMatches(HISTORY, new Map([["c.yml", "# git push --force\n"]])),
        ).toEqual([]);
        const opens: Fields = { authorises: ["history:w.yml"], words: "w" };
        expect(authorisedDoors([opens])).toEqual(new Set(["history:w.yml"]));
        expect(
            authorisedDoors([{ authorises: ["history:w.yml"], source: "s" }]),
        ).toEqual(new Set());
        expect(authorisedDoors([{ ...opens, status: AWAITING }])).toEqual(
            new Set(),
        );
    });
});

function doorList(): Door[] {
    return DOOR_IDS.toSorted().map((id) => ({
        id,
        kind: "k",
        irreversible_because: "r",
        recognise: ["x"],
        example: "x",
        instead: "i",
    }));
}

function found(real: readonly Door[], command: string): string[] {
    return doorMatches(real, new Map([["a.sh", command]])).map((m) => m.door);
}

/** Each command is recognised by the door it names (and by no other door of the list). */
function expectDoor(
    real: readonly Door[],
    door: string,
    commands: readonly string[],
): void {
    for (const command of commands)
        expect(found(real, command), command).toContain(door);
}

function expectNone(real: readonly Door[], commands: readonly string[]): void {
    for (const command of commands)
        expect(found(real, command), command).toEqual([]);
}

describe("R25", () => {
    test("test_R25_one_way_doors_list_well_formed", () => {
        expect(doorFaults(loadDoors())).toEqual([]);
    });

    test("test_R25_one_way_doors_list_well_formed_detects_violation", () => {
        const doors = doorList();
        const [first = {}, ...rest] = doors;
        expect(doorFaults(doors)).toEqual([]);
        expect(doorFaults(doors.slice(1))).not.toEqual([]);
        expect(doorFaults([{ ...first, example: "y" }, ...rest])).not.toEqual(
            [],
        );
        expect(
            doorFaults([{ ...first, recognise: ["("] }, ...rest]),
        ).not.toEqual([]);
        expect(doorFaults([{ ...first, instead: "" }, ...rest])).not.toEqual(
            [],
        );
        const real = loadDoors();
        // The label operations of a product on its own issues are no door.
        expectNone(real, [
            'gh api --method POST "repos/$repo/issues/$number/labels" -f "labels[]=x"',
            'gh api --method DELETE "repos/$repo/issues/$number/labels/autorelease%3A%20pending"',
            'gh api --method POST "repos/$owner/${name}/issues/${n}/labels"',
            "gh api --method DELETE repos/$repo/issues/$number/labels/$label",
        ]);
        // Anything that only looks like one is a door.
        for (const command of [
            'gh api --method DELETE "repos/$repo"',
            'gh api --method DELETE "repos/$repo/git/refs/heads/$branch"',
            'gh api --method DELETE "repos/$repo/issues/$number/labels/$(cmd)"',
            'gh api --method DELETE "repos/$repo/issues/$number/labels/x/../y"',
            'gh api --method POST "repos/$repo/issues/${number:-1}/labels"',
            'gh api --method DELETE "repos/$repo/issues/$number/labels/pre$x"',
            'gh api --method DELETE "$endpoint"',
            'gh api --method DELETE "repos/$repo/issues/$number/labels/$(cmd arg)"',
        ]) {
            const matched = found(real, command);
            expect(
                matched.includes("delete") || matched.includes("settings"),
                command,
            ).toBe(true);
        }
        const label =
            "gh api --method POST repos/o/r/issues/7/labels -f 'labels[]=x'";
        const unlabel = "gh api --method DELETE repos/o/r/issues/7/labels/x";
        expectNone(real, [label, unlabel]);
        const cases: readonly (readonly [string, string])[] = [
            [
                `gh api --method DELETE repos/o/r/git/refs/heads/b && ${unlabel}`,
                "delete",
            ],
            [
                "gh api --method DELETE repos/o/r/git/refs/heads/b # repos/o/r/issues/1/labels",
                "delete",
            ],
            ["gh api --method DELETE 'repos/o/r?x=/issues/1/labels'", "delete"],
            [
                "gh api --method DELETE repos/o/r/git/refs/heads/fix/issues/1/labels",
                "delete",
            ],
            [
                "gh api --method PATCH repos/o/r -f description=issues/1/labels",
                "settings",
            ],
            ["gh api --method DELETE repos/o/r/issues/1/labels?x=1", "delete"],
            ["gh api --method DELETE repos/o/r/git/refs/heads/b", "delete"],
            ["gh api -X DELETE /orgs/o/packages/container/p", "delete"],
            ["gh api --method DELETE repos/o/r", "delete"],
            ["gh api --method PATCH repos/o/r -f private=false", "settings"],
        ];
        for (const [command, door] of cases) expectDoor(real, door, [command]);
        const ref = "repos/o/r/git/refs/heads/b";
        expectDoor(
            real,
            "delete",
            [
                "-X 'DELETE'",
                '--method "DELETE"',
                "-X  DELETE",
                "-iXDELETE",
                "-X delete",
                "--method=delete",
                "-i -X=DELETE",
            ].map((spelling) => `gh api ${spelling} ${ref}`),
        );
        expectDoor(
            real,
            "settings",
            ["-X 'PATCH'", "-iXPATCH", "--method  put", '-X "POST"'].map(
                (spelling) => `gh api ${spelling} repos/o/r -f private=false`,
            ),
        );
        expect(ghApiCalls("gh api -X GET repos/o/r -f x=DELETE")).toEqual([
            { methods: ["GET"], positional: ["repos/o/r"] },
        ]);
        expectNone(real, ["gh api -X GET repos/o/r -f x=DELETE"]);
        for (const spelling of [
            "-XDELETE",
            "-X DELETE",
            "-X=DELETE",
            "--method=DELETE",
        ])
            expectDoor(
                real,
                "delete",
                ["repos/o/r", ref].map(
                    (target) => `gh api ${spelling} ${target}`,
                ),
            );
        expectDoor(
            real,
            "delete",
            ["-X delete", "--method delete", "-Xdelete", "-X=Delete"].map(
                (spelling) => `gh api ${spelling} repos/o/r`,
            ),
        );
        expectDoor(
            real,
            "settings",
            ["-XPATCH", "-X patch", "--method=patch", "-X=PATCH"].map(
                (spelling) => `gh api ${spelling} repos/o/r -f private=false`,
            ),
        );
        expectNone(
            real,
            ["-XPOST", "-X=post", "--method=POST", "--method post"].map(
                (spelling) =>
                    `gh api ${spelling} repos/o/r/issues/7/labels -f 'labels[]=x'`,
            ),
        );
        for (const spelling of [
            "-XDELETE",
            "-X delete",
            "-X=DELETE",
            "--method=delete",
        ]) {
            expectNone(real, [
                `gh api ${spelling} repos/o/r/issues/7/labels/x`,
            ]);
            expectDoor(real, "delete", [
                `gh api ${spelling} repos/o/r/issues/7/labels/..`,
                `gh api ${spelling} repos/o/r/issues/7/labels/.`,
            ]);
        }
    });

    // The reading of a line by the words a shell makes of it (shlex.split, in the Python of old).
    test("shell words are split as a POSIX shell splits them", () => {
        expect(shellSplit("gh api -X 'DELETE' \"a b\" c\\ d")).toEqual([
            "gh",
            "api",
            "-X",
            "DELETE",
            "a b",
            "c d",
        ]);
        expect(shellSplit('echo ""')).toEqual(["echo", ""]);
        expect(shellSplit('echo "a\\"b\\c"')).toEqual(["echo", 'a"b\\c']);
        expect(shellSplit("echo 'open")).toBeNull();
        expect(shellSplit("echo \\")).toBeNull();
        expect(endpointOf("run: gh api repos/o/r/issues/1/labels -f x=1")).toBe(
            "repos/o/r/issues/1/labels",
        );
        expect(endpointOf("gh api a b")).toBeUndefined();
        expect(endpointOf("gh api a # b")).toBeUndefined();
    });
});

// ---- A closed postmortem names its protection --------------------------------------

function workStemsNear(root: string): Set<string> {
    for (const work of [
        join(root, "work"),
        join(resolve(root, ".."), "work"),
    ]) {
        if (existsSync(work)) return new Set(markdownIn(work).map(stem));
    }
    return new Set();
}

describe("incident is recorded before any fix and closed with a protection", () => {
    recordsTest(
        "test_incident_is_recorded_before_any_fix_and_closed_with_a_protection",
        () => {
            const template = fieldsOf(
                join(ROOT, "references", "templates", "postmortem.md"),
            );
            const stems = workStemsNear(records());
            expect(Object.keys(template ?? {}).toSorted()).toEqual(
                [...POSTMORTEM_FIELDS].toSorted(),
            );
            const faults: string[] = [];
            for (const path of markdownIn(join(records(), "postmortems"))) {
                if (path.endsWith("README.md")) continue;
                faults.push(
                    ...postmortemFaults(fieldsOf(path), stems).map(
                        (f) => `${stem(path)}.md: ${f}`,
                    ),
                );
            }
            expect(faults).toEqual([]);
        },
    );

    test("test_incident_is_recorded_before_any_fix_and_closed_with_a_protection_detects_violation", () => {
        const stems = new Set([
            "2026-12-04-an-incident",
            "2026-12-04-the-protection",
        ]);
        const good: Fields = {
            state: "closed",
            incident: "2026-12-04-an-incident",
            protection: "2026-12-04-the-protection",
        };
        expect(postmortemFaults(good, stems)).toEqual([]);
        expect(
            postmortemFaults({ ...good, state: "open", protection: "" }, stems),
        ).toEqual([]);
        expect(
            postmortemFaults({ ...good, protection: "" }, stems),
            "closed, no protection",
        ).not.toEqual([]);
        expect(
            postmortemFaults({ ...good, protection: "  " }, stems),
        ).not.toEqual([]);
        expect(
            postmortemFaults({ ...good, protection: "2026-12-04-gone" }, stems),
        ).not.toEqual([]);
        expect(
            postmortemFaults(
                { ...good, protection: "mise run x:check" },
                stems,
            ),
        ).toEqual([]);
        expect(
            postmortemFaults({ ...good, incident: "2026-12-04-gone" }, stems),
        ).not.toEqual([]);
        expect(postmortemFaults({ ...good, incident: "" }, stems)).not.toEqual(
            [],
        );
        expect(postmortemFaults({ ...good, state: "done" }, stems)).not.toEqual(
            [],
        );
        expect(postmortemFaults(null, stems)).not.toEqual([]);
    });
});

// ---- A closed incident has a postmortem, a learning or a reason --------------------

describe("every closed incident has a postmortem, a learning or a reason", () => {
    recordsTest(
        "test_every_closed_incident_has_a_postmortem_a_learning_or_a_reason",
        () => {
            let work = join(records(), "work");
            if (!existsSync(work))
                work = join(resolve(records(), ".."), "work");
            const incidents = new Map(
                markdownIn(work).map((path) => {
                    const text = read(path);
                    return [
                        stem(path),
                        [frontMatter(text), text] as const,
                    ] as const;
                }),
            );
            const postmortems = new Set<string | undefined>();
            for (const path of markdownIn(join(records(), "postmortems"))) {
                if (!path.endsWith("README.md"))
                    postmortems.add(textOf(fieldsOf(path), "incident"));
            }
            const learnings = markdownIn(join(records(), "learnings")).map(
                read,
            );
            expect(
                closedIncidentFaults(incidents, postmortems, learnings),
            ).toEqual([]);
        },
    );

    test("test_every_closed_incident_has_a_postmortem_a_learning_or_a_reason_detects_violation", () => {
        const name = "2026-12-04-a-failed-run";
        const fields: Fields = { type: "incident", state: "done" };
        const closed = new Map([
            [name, [fields, "## Log\n- closed\n"] as const],
        ]);
        const noPostmortems = new Set<string | undefined>();
        expect(closedIncidentFaults(closed, noPostmortems, [])).not.toEqual([]);
        expect(closedIncidentFaults(closed, new Set([name]), [])).toEqual([]);
        expect(
            closedIncidentFaults(closed, noPostmortems, [
                `cites work/${name}.md`,
            ]),
        ).toEqual([]);
        const line =
            "- 2026-12-04: no postmortem needed: one run, no data lost\n";
        expect(
            closedIncidentFaults(
                new Map([[name, [fields, line] as const]]),
                noPostmortems,
                [],
            ),
        ).toEqual([]);
        expect(
            closedIncidentFaults(
                new Map([
                    [name, [fields, "- no postmortem needed: ok\n"] as const],
                ]),
                noPostmortems,
                [],
            ),
        ).not.toEqual([]);
        const opened = new Map([
            [name, [{ type: "incident", state: "open" }, ""] as const],
        ]);
        expect(closedIncidentFaults(opened, noPostmortems, [])).toEqual([]);
        const other = new Map([
            [name, [{ type: "work-item", state: "done" }, ""] as const],
        ]);
        expect(closedIncidentFaults(other, noPostmortems, [])).toEqual([]);
    });
});

// ---- R26: a standing authorisation has scope, class and end ------------------------

describe("R26", () => {
    recordsTest("test_R26_authorisations_have_scope_class_end", () => {
        const faults: string[] = [];
        for (const path of markdownIn(join(records(), "decisions"))) {
            const fields = fieldsOf(path);
            if (fields === null) continue;
            faults.push(
                ...authorisationFaults(fields).map(
                    (f) => `${stem(path)}: ${f}`,
                ),
            );
        }
        const template = fieldsOf(
            join(ROOT, "references", "templates", "decision.md"),
        );
        expect(authorisationFaults(template ?? {})).toEqual([]);
        expect(faults).toEqual([]);
    });

    test("test_R26_authorisations_have_scope_class_end_detects_violation", () => {
        const full: Fields = { scope: "s", class: "c", end: "until revoked" };
        expect(authorisationFaults({})).toEqual([]);
        expect(authorisationFaults(full)).toEqual([]);
        expect(authorisationFaults({ ...full, end: "2026-12-31" })).toEqual([]);
        expect(authorisationFaults({ ...full, end: "event: release" })).toEqual(
            [],
        );
        expect(authorisationFaults({ ...full, end: "" })).not.toEqual([]);
        expect(authorisationFaults({ ...full, scope: "" })).not.toEqual([]);
        expect(authorisationFaults({ ...full, class: "" })).not.toEqual([]);
        expect(authorisationFaults({ ...full, end: "soon" })).not.toEqual([]);
        expect(authorisationFaults({ authorises: ["publish:x"] })).not.toEqual(
            [],
        );
        const waiting: Fields = { status: AWAITING };
        expect(authorisationFaults(waiting)).toEqual([]);
        expect(
            authorisationFaults({
                ...waiting,
                end: "event: the founder confirms",
            }),
        ).not.toEqual([]);
        expect(
            authorisationFaults({ ...waiting, authorises: ["publish:x"] }),
        ).not.toEqual([]);
    });
});

// ---- R27: every line of the founder's profile names its evidence class -------------

pair(
    "test_R27_founder_profile_marks_evidence",
    () => {
        expect(profileFaults(read(FOUNDER))).toEqual([]);
    },
    () => {
        expect(
            profileFaults("- A line. [words]\n- Another. [inferred]\n"),
        ).toEqual([]);
        expect(profileFaults("- A line.\n")).not.toEqual([]);
        expect(profileFaults("- A line. [guess]\n")).not.toEqual([]);
        expect(profileFaults("No lines.\n")).not.toEqual([]);
        expect(
            profileFaults(
                "- A line. [words]\n- Another.\n# The founder team\n- B.\n",
            ),
        ).not.toEqual([]);
        expect(profileFaults("# The founder team\n- B.\n")).not.toEqual([]);
        expect(
            profileFaults("- A line. [words]\n# The founder team\n- B.\n"),
        ).toEqual([]);
    },
);
