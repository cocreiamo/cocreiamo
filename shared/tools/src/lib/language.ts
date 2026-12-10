// The language of requirement text (requirements/requirements-model.md, rule 14).
//
// A requirement is read by agents and by people who must test it, so its statement avoids what cannot
// be tested or leaves a way out. Six rules, each a function of the text:
// - vague: a word or phrase that no test can decide ("fast", "adequate", "user-friendly");
// - escape: a clause that lets the statement not hold ("if possible", "as appropriate");
// - undetermined: a placeholder left in the text ("TBD");
// - no-shall and many-shall: a requirement states exactly one "shall";
// - passive: "shall be <done>" with no actor named by "by", where a person cannot tell who must do it.
//
// A finding is lifted only by an entry of the allow file (default `<model>/language-allow.toml`):
//   [[allow]]
//   requirement = "everyRequirementHasSource"
//   rule = "many-shall"
//   term = "shall"          # optional: only this term; without it, every finding of the rule
//   reason = "Three outcomes of one check, each a case of the same statement"
// An entry needs a reason of at least four words, must name a requirement of the model, and must lift
// a finding that exists: a stale entry is a fault.
import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { parseTomlText } from "../../../core/src/index.ts";
import { exportModel, requirementDocs } from "../../../core/src/sysml.ts";

export const RULES = [
    "vague",
    "escape",
    "undetermined",
    "no-shall",
    "many-shall",
    "passive",
] as const;
export type Rule = (typeof RULES)[number];

const VAGUE = [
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
];
const ESCAPE = [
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
];
const UNDETERMINED = [
    "tbd",
    "tbc",
    "tbr",
    "to be determined",
    "to be confirmed",
];

// Past participles that do not end in -ed or -en.
const IRREGULAR = new Set([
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
]);
const PARTICIPLE_NOT = new Set([
    "seen",
    "open",
    "green",
    "token",
    "even",
    "when",
    "then",
    "often",
]);
const SENTENCE_END = /[.;:]\s/;

/** One finding: the rule and the term that broke it. */
export interface Finding {
    readonly rule: Rule;
    readonly term: string;
}

/** The statement on one line, without the leading stars of a comment block. */
export function normalise(text: string): string {
    return text.replace(/\s*\n\s*\*?\s*/g, " ").trim();
}

const escapeRegExp = (text: string): string =>
    text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

function occurrences(term: string, text: string): number {
    return [
        ...text.matchAll(
            new RegExp(`(?<![\\w-])${escapeRegExp(term)}(?![\\w-])`, "gi"),
        ),
    ].length;
}

/** `shall be <participle>` (or `shall not be`) whose sentence names no actor with `by`. */
export function passives(text: string): Finding[] {
    const found: Finding[] = [];
    for (const match of text.matchAll(/\bshall (?:not )?be (\w+)(.*)/gi)) {
        const word = (match[1] ?? "").toLowerCase();
        const participle =
            ((word.endsWith("ed") || word.endsWith("en")) &&
                !PARTICIPLE_NOT.has(word)) ||
            IRREGULAR.has(word);
        const rest = `${match[2] ?? ""} `.split(SENTENCE_END, 1)[0] ?? "";
        if (participle && !/\bby\b/i.test(rest))
            found.push({ rule: "passive", term: `be ${word}` });
    }
    return found;
}

/** The findings of one requirement statement; a term found twice is found twice. */
export function findings(statement: string): Finding[] {
    const text = normalise(statement);
    const found: Finding[] = [];
    for (const [rule, words] of [
        ["vague", VAGUE],
        ["escape", ESCAPE],
        ["undetermined", UNDETERMINED],
    ] as const)
        for (const word of words)
            for (let i = occurrences(word, text); i > 0; i--)
                found.push({ rule, term: word });
    const shalls = occurrences("shall", text);
    if (shalls === 0) found.push({ rule: "no-shall", term: "shall" });
    else if (shalls > 1) found.push({ rule: "many-shall", term: "shall" });
    found.push(...passives(text));
    return found;
}

/** An entry of the allow file. */
export interface AllowEntry {
    readonly requirement?: string;
    readonly rule?: string;
    readonly term?: string;
    readonly reason?: string;
}

export interface CheckedEntry {
    readonly entry: AllowEntry;
    readonly faults: string[];
}

/** The entries of the allow file, with their own faults. */
export function readAllow(path: string): CheckedEntry[] {
    if (!existsSync(path)) return [];
    const data = parseTomlText(path, readFileSync(path, "utf8")) as {
        allow?: AllowEntry[];
    };
    return (data.allow ?? []).map((entry) => {
        const faults: string[] = [];
        if (!entry.requirement)
            faults.push("an allow entry has no requirement");
        if (!(RULES as readonly string[]).includes(entry.rule ?? ""))
            faults.push(
                `an allow entry has no rule of (${RULES.map((r) => `'${r}'`).join(", ")})`,
            );
        if (
            String(entry.reason ?? "")
                .split(/\s+/)
                .filter(Boolean).length < 4
        )
            faults.push(
                `allow ${entry.requirement}/${entry.rule}: a reason of at least four words is needed`,
            );
        return { entry, faults };
    });
}

const byText = (a: string, b: string): number => (a < b ? -1 : a > b ? 1 : 0);

/** The faults of {requirement: text} given the entries of the allow file. */
export function languageFaults(
    docs: ReadonlyMap<string, string>,
    allow: readonly CheckedEntry[],
): string[] {
    const faults: string[] = allow.flatMap((a) => a.faults);
    const used = new Set<number>();
    for (const requirement of [...docs.keys()].toSorted(byText)) {
        const unique = new Map<string, Finding>();
        for (const f of findings(docs.get(requirement) ?? ""))
            unique.set(`${f.rule}\0${f.term}`, f);
        const ordered = [...unique.values()].toSorted(
            (a, b) => byText(a.rule, b.rule) || byText(a.term, b.term),
        );
        for (const { rule, term } of ordered) {
            const lifted = allow.flatMap(({ entry }, i) =>
                entry.requirement === requirement &&
                entry.rule === rule &&
                (entry.term ?? term) === term
                    ? [i]
                    : [],
            );
            if (lifted.length > 0) {
                for (const i of lifted) used.add(i);
                continue;
            }
            faults.push(`${requirement}: ${rule}: '${term}'`);
        }
    }
    allow.forEach(({ entry, faults: own }, i) => {
        if (!docs.has(entry.requirement ?? ""))
            faults.push(`allow: ${entry.requirement} is not a requirement`);
        else if (!used.has(i) && own.length === 0)
            faults.push(
                `allow: ${entry.requirement}/${entry.rule} lifts no finding, remove it`,
            );
    });
    return faults;
}

export function run(
    root: string,
    modelDir = "requirements",
    allowFile?: string,
): number {
    const docs = requirementDocs(exportModel(modelDir, { root }));
    const path =
        allowFile === undefined
            ? join(root, modelDir, "language-allow.toml")
            : resolve(allowFile);
    const faults = languageFaults(docs, readAllow(path));
    for (const line of faults) console.error(`requirements:language: ${line}`);
    return faults.length > 0 ? 1 : 0;
}
