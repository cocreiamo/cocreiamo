// Every citation of a rule of a skill finds a rule of that number in that skill.
//
// What it proves: a cited number exists. What it does not: that it is the rule meant, so a citation that
// lands on a different existing rule is caught only by a reader, the judge. It reads every text file the
// repository holds that can cite a rule (Markdown, the model, TypeScript, TOML, YAML, the scripts of
// mise-tasks), in the forms the repository uses.
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative, sep } from "node:path";

export const IGNORED: ReadonlySet<string> = new Set([
    ".git",
    ".cache",
    ".venv",
    "node_modules",
    "__pycache__",
]);
export const SUFFIXES: ReadonlySet<string> = new Set([
    ".md",
    ".sysml",
    ".ts",
    ".toml",
    ".yml",
    ".yaml",
]);

const NUMBERS = "rules? (\\d+)(?: (to|and) (\\d+))?";
const BY_PATH = new RegExp(
    `skills/([a-z][a-z-]*)/SKILL\\.md\`?,? ${NUMBERS}`,
    "g",
);
const OF_PATH = new RegExp(
    `${NUMBERS} of \`?skills/([a-z][a-z-]*)/SKILL\\.md`,
    "g",
);
const OF_SKILL = new RegExp(`${NUMBERS} of the skill ([a-z][a-z-]*)`, "g");
const UNNAMED = new RegExp(`\\b[Rr]${NUMBERS.slice(1)}`, "g");

export type Range = "to" | "and" | undefined;

export interface Citation {
    readonly skill: string;
    readonly first: number;
    readonly how: Range;
    readonly last: number | undefined;
}

/** The numbers of the rules of a skill: the numbered lines of its Rules section. */
export function rulesOf(text: string): Set<number> {
    const section =
        (text.split("## Rules").slice(1).join("## Rules") || text).split(
            "\n## ",
        )[0] ?? "";
    return new Set(
        [...section.matchAll(/^(\d+)\. /gm)].map((m) => Number(m[1])),
    );
}

function citation(
    skill: string | undefined,
    first: string | undefined,
    how: string | undefined,
    last: string | undefined,
): Citation {
    return {
        skill: skill ?? "",
        first: Number(first),
        how: how === "to" || how === "and" ? how : undefined,
        last: last === undefined ? undefined : Number(last),
    };
}

function escapeRegExp(text: string): string {
    return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/** Every citation in a text: the skill named by its path, by "of the skill", by its bare name, or, inside a skill, unnamed. */
export function cited(
    path: string,
    rawText: string,
    stems: readonly string[],
): Citation[] {
    let text = rawText.replace(/\s+/g, " ");
    const found: Citation[] = [];
    for (const m of text.matchAll(BY_PATH))
        found.push(citation(m[1], m[2], m[3], m[4]));
    text = text.replace(BY_PATH, "");
    for (const m of text.matchAll(OF_PATH))
        found.push(citation(m[4], m[1], m[2], m[3]));
    text = text.replace(OF_PATH, "");
    for (const m of text.matchAll(OF_SKILL))
        found.push(citation(m[4], m[1], m[2], m[3]));
    text = text.replace(OF_SKILL, "");
    if (stems.length > 0) {
        const bare = new RegExp(
            `\\b(${stems.map(escapeRegExp).join("|")}),? r(ule \\d+)`,
            "g",
        );
        for (const m of text.matchAll(bare))
            found.push(citation(m[1], m[2]?.slice(4), undefined, undefined));
        text = text.replace(bare, "");
    }
    if (path.startsWith("skills/")) {
        const own = path.split("/")[1] ?? "";
        for (const m of text.matchAll(UNNAMED))
            found.push(citation(own, m[1], m[2], m[3]));
    }
    return found;
}

/** files: the text by path; skills: the rule numbers by skill name. */
export function citationFaults(
    files: Readonly<Record<string, string>>,
    skills: Readonly<Record<string, ReadonlySet<number>>>,
): string[] {
    const faults: string[] = [];
    for (const path of Object.keys(files).toSorted()) {
        for (const c of cited(
            path,
            files[path] ?? "",
            Object.keys(skills).toSorted(),
        )) {
            const rules = skills[c.skill];
            if (rules === undefined) {
                faults.push(
                    `${path}: cites the skill ${c.skill}, which does not exist`,
                );
                continue;
            }
            let wanted = [c.first];
            if (c.how === "and") wanted.push(c.last ?? c.first);
            if (c.how === "to")
                wanted = Array.from(
                    { length: Math.max(0, (c.last ?? c.first) - c.first + 1) },
                    (_, i) => c.first + i,
                );
            const held = [...rules].toSorted((a, b) => a - b);
            for (const n of wanted)
                if (!rules.has(n))
                    faults.push(
                        `${path}: cites rule ${String(n)} of ${c.skill}, which has rules [${held.join(", ")}]`,
                    );
        }
    }
    return faults;
}

function walk(directory: string, visit: (path: string) => void): void {
    for (const entry of readdirSync(directory, {
        withFileTypes: true,
    }).toSorted((a, b) => a.name.localeCompare(b.name))) {
        if (IGNORED.has(entry.name)) continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) walk(path, visit);
        else if (statSync(path).isFile()) visit(path);
    }
}

/** The files of `root` that can cite a rule, by path relative to `root`; `exclude` is the test that holds examples of citations. */
export function repositoryFiles(
    root: string,
    exclude: readonly string[],
): Record<string, string> {
    const held: Record<string, string> = {};
    walk(root, (path) => {
        const below = relative(root, path).split(sep).join("/");
        if (exclude.includes(below)) return;
        const dot = below.lastIndexOf(".");
        const suffix = dot > below.lastIndexOf("/") ? below.slice(dot) : "";
        if (SUFFIXES.has(suffix) || below.startsWith("mise-tasks/"))
            held[below] = readFileSync(path, "utf8");
    });
    return held;
}

/** The rules of every skill under `<root>/skills`. */
export function skillRules(root: string): Record<string, Set<number>> {
    const skills: Record<string, Set<number>> = {};
    for (const name of readdirSync(join(root, "skills")).toSorted()) {
        const file = join(root, "skills", name, "SKILL.md");
        try {
            skills[name] = rulesOf(readFileSync(file, "utf8"));
        } catch {
            continue;
        }
    }
    return skills;
}
