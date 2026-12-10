// The checks of the requirements as a set (requirements/requirements-model.md, rules 16 to 21): the
// concerns, the assumptions, the records of verifications that are no test, duplicates, thresholds and
// the baseline. Each check is a function of its inputs; the companion test of each feeds it a wrong one.
import { createHash } from "node:crypto";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { basename, join, relative, resolve } from "node:path";
import { spawnSync } from "../../../core/src/process.ts";

import { parse as parseToml } from "smol-toml";

import {
    assumptions,
    characteristics,
    concerns,
    exportModel,
    framedConcerns,
    requirementDocs,
    sources,
    thresholds,
    verificationMethods,
    verifications,
    type Assumption,
    type Concern,
    type ExportOptions,
    type Model,
    type Quantity,
} from "../../../core/src/sysml.ts";
import { ratio } from "./similarity.ts";

export const METHODS = [
    "test",
    "inspection",
    "analysis",
    "demonstration",
] as const;
const DECISION_ID = /^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$/;
export const MIN_WORDS = 3;
/** The threshold maxStatementSimilarityPercent of requirements/no-two-requirements-state-the-same.sysml. */
export const SAME_PERCENT = 92;
export const UNFRAMED_FILE = "unframed.toml";
export const BASELINE_FILE = "baseline.toml";
export const INSPECTIONS_FILE = "inspections-pending.toml";
const RECORD_FIELDS = [
    "requirement",
    "method",
    "date",
    "result",
    "holds",
] as const;

export type Framed = ReadonlyMap<string, readonly (string | null)[]>;
export interface BaselineEntry {
    readonly digest: string | null | undefined;
    readonly decision: string | null | undefined;
}
export type Baseline = ReadonlyMap<string, BaselineEntry>;

const words = (text: string): string[] =>
    text.split(/\s+/).filter((word) => word !== "");
const sorted = <T>(items: Iterable<T>): T[] => [...items].toSorted();

// ---- Concerns (rule 16) ----------------------------------------------------------------

/** Completeness: a concern names a stakeholder and says what it wants, and at least one requirement frames it. */
export function concernFaults(
    declared: ReadonlyMap<string, Concern>,
    framed: Framed,
): string[] {
    const faults: string[] = [];
    const used = new Set<string>();
    for (const names of framed.values())
        for (const name of names) if (name) used.add(name);
    for (const name of sorted(declared.keys())) {
        const concern = declared.get(name) as Concern;
        if (!concern.stakeholders.some((s) => s))
            faults.push(
                `concern ${name}: no stakeholder (\`stakeholder <name> : <Type>;\`)`,
            );
        if (words(concern.doc).length < MIN_WORDS)
            faults.push(`concern ${name}: its words are shorter than three`);
        if (!used.has(name))
            faults.push(
                `concern ${name}: no requirement frames it (\`frame <Package>::${name};\`)`,
            );
    }
    return faults;
}

/** A requirement frames a concern of the model, or is listed in `unframed` (the ones that existed before this rule, which only shrinks). */
export function framingFaults(
    requirements: ReadonlySet<string>,
    framed: Framed,
    unframed: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    for (const requirement of sorted(requirements)) {
        const names = framed.get(requirement) ?? [];
        if (names.includes(null))
            faults.push(
                `${requirement}: a frame refers to no concern of the model ` +
                    "(`frame <Package>::<concern>;`, not `frame concern <name>;`, which declares a new one)",
            );
        if (names.some((n) => n)) {
            if (unframed.has(requirement))
                faults.push(
                    `${requirement}: frames a concern and is still in ${UNFRAMED_FILE}: ` +
                        "run `mise run requirements:generate-lists`",
                );
        } else if (!unframed.has(requirement))
            faults.push(
                `${requirement}: frames no concern: a requirement frames at least one ` +
                    "concern (`frame <Package>::<concern>;`); only the requirements listed in " +
                    `${UNFRAMED_FILE} are exempt, and no name is added to it`,
            );
    }
    for (const name of sorted(unframed))
        if (!requirements.has(name))
            faults.push(
                `${name}: listed in ${UNFRAMED_FILE} but is not a requirement`,
            );
    return faults;
}

/** A list that only shrinks: the names of `after` that `before` did not hold; `before` is null when there is no earlier list. */
export function growthFaults(
    before: readonly string[] | null,
    after: readonly string[],
    label: string,
): string[] {
    if (before === null) return [];
    const held = new Set(before);
    return sorted(after)
        .filter((name) => !held.has(name))
        .map((name) => `${name}: added to ${label}, which only shrinks`);
}

/** The list to write: the requirements that frame nothing, and, once a list exists, only those it already held. */
export function nextUnframed(
    requirements: ReadonlySet<string>,
    framed: Framed,
    previous: readonly string[] | null,
): string[] {
    const held = previous === null ? null : new Set(previous);
    return sorted(requirements).filter(
        (name) =>
            !(framed.get(name) ?? []).some((n) => n) &&
            (held === null || held.has(name)),
    );
}

// ---- Assumptions (rule 17) --------------------------------------------------------------

/** An assumption is prose of at least three words that holds no "shall", and the names of the assumptions of one requirement differ. */
export function assumptionFaults(
    found: ReadonlyMap<string, readonly Assumption[]>,
): string[] {
    const faults: string[] = [];
    for (const requirement of sorted(found.keys())) {
        const held = found.get(requirement) ?? [];
        const names = held.map((a) => a.name).filter((n): n is string => !!n);
        for (const name of sorted(
            new Set(
                names.filter((n) => names.filter((m) => m === n).length > 1),
            ),
        ))
            faults.push(`${requirement}: two assumptions are named ${name}`);
        held.forEach((assumption, at) => {
            const label = assumption.name || `number ${at + 1}`;
            if (words(assumption.doc).length < MIN_WORDS)
                faults.push(
                    `${requirement}: assumption ${label} is not a statement of three words`,
                );
            if (/\bshall\b/i.test(assumption.doc))
                faults.push(
                    `${requirement}: assumption ${label} says shall: a condition is stated ` +
                        "as what is taken to be true, and what must happen is a requirement",
                );
        });
    }
    return faults;
}

// ---- Verification methods (rule 20) -----------------------------------------------------

/** The flat `key: value` lines between the two `---` lines of a record, or null when the text has none. */
export function frontMatter(text: string): Map<string, string> | null {
    const lines = text.split(/\r?\n/);
    if (lines[0]?.trim() !== "---") return null;
    const fields = new Map<string, string>();
    for (const line of lines.slice(1)) {
        if (line.trim() === "---") return fields;
        const colon = line.indexOf(":");
        if (colon >= 0)
            fields.set(
                line.slice(0, colon).trim(),
                line
                    .slice(colon + 1)
                    .trim()
                    .replace(/^"+|"+$/g, ""),
            );
    }
    return null;
}

const isoDate = (value: string): Date | null => {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) return null;
    const date = new Date(`${value}T00:00:00Z`);
    return Number.isNaN(date.getTime()) ||
        date.toISOString().slice(0, 10) !== value
        ? null
        : date;
};

/** The record of a verification that is not a test: front matter with the requirement it verifies, its method, the date, the result `pass` and what it holds. */
export function recordFaults(
    name: string,
    method: string,
    requirements: ReadonlySet<string>,
    text: string | undefined,
    today: Date,
): string[] {
    if (text === undefined)
        return [
            `${name}: no record records/${name}.md (a ${method} holds its result there)`,
        ];
    const fields = frontMatter(text);
    if (fields === null)
        return [
            `${name}: the record has no front matter between two --- lines`,
        ];
    const faults = RECORD_FIELDS.filter((key) => !fields.get(key)).map(
        (key) => `${name}: the record has no ${key}`,
    );
    const requirement = fields.get("requirement");
    if (requirement && !requirements.has(requirement))
        faults.push(
            `${name}: the record is about ${requirement}, which the verification does not verify`,
        );
    const said = fields.get("method");
    if (said && said !== method)
        faults.push(
            `${name}: the record says ${said}, the verification ${method}`,
        );
    const result = fields.get("result");
    if (result && result !== "pass")
        faults.push(`${name}: the result of the record is ${result}, not pass`);
    const date = fields.get("date");
    if (date) {
        const when = isoDate(date);
        if (when === null)
            faults.push(`${name}: the date '${date}' is not yyyy-mm-dd`);
        else if (when > today)
            faults.push(`${name}: the date ${date} is in the future`);
    }
    const holds = fields.get("holds");
    if (holds && words(holds).length < MIN_WORDS)
        faults.push(`${name}: \`holds\` is shorter than three words`);
    return faults;
}

/** `methods` {verification: method}, `found` {verification: requirements it verifies}, `records` {verification: text of its record}, `pending` the names of the inspections not yet done. A test is named test_...; any other method is named <method>_... and has a record, or is listed as pending until its first real act; a record is of a verification. */
export function methodFaults(
    methods: ReadonlyMap<string, string>,
    found: ReadonlyMap<string, ReadonlySet<string>>,
    records: ReadonlyMap<string, string>,
    today: Date,
    pending: readonly string[] = [],
): string[] {
    const faults: string[] = [];
    const listed = new Set(pending);
    for (const name of sorted(methods.keys())) {
        const method = methods.get(name) as string;
        if (!(METHODS as readonly string[]).includes(method)) {
            faults.push(
                `${name}: method '${method}' is not one of (${METHODS.map((m) => `'${m}'`).join(", ")})`,
            );
            continue;
        }
        if (!name.startsWith(`${method}_`))
            faults.push(
                `${name}: a verification by ${method} is named ${method}_<what>`,
            );
        if (method === "test") {
            if (records.has(name))
                faults.push(`${name}: a test has no record, only its test`);
            if (listed.has(name))
                faults.push(`${name}: a test is no inspection to do`);
            continue;
        }
        if (listed.has(name)) {
            if (records.has(name))
                faults.push(
                    `${name}: has a record and is still in ${INSPECTIONS_FILE}: ` +
                        "run `mise run requirements:generate-lists`",
                );
            continue;
        }
        faults.push(
            ...recordFaults(
                name,
                method,
                found.get(name) ?? new Set(),
                records.get(name),
                today,
            ),
        );
    }
    for (const name of sorted(listed))
        if (!methods.has(name))
            faults.push(
                `${name}: listed in ${INSPECTIONS_FILE} but is no verification`,
            );
    for (const name of sorted(records.keys()))
        if (!methods.has(name))
            faults.push(`records/${name}.md: no verification of that name`);
    return faults;
}

/** The list to write: the verifications that are no test and have no record, and, once a list exists, only those it already held. */
export function nextInspections(
    methods: ReadonlyMap<string, string>,
    records: ReadonlyMap<string, string>,
    previous: readonly string[] | null,
): string[] {
    const held = previous === null ? null : new Set(previous);
    return sorted(methods.keys()).filter(
        (name) =>
            methods.get(name) !== "test" &&
            !records.has(name) &&
            (held === null || held.has(name)),
    );
}

/** {verification name: text} of the files `<name>.md` of a folder (README excluded). */
export function readRecords(folder: string): Map<string, string> {
    const records = new Map<string, string>();
    if (!existsSync(folder) || !statSync(folder).isDirectory()) return records;
    for (const file of readdirSync(folder).toSorted())
        if (file.endsWith(".md") && file !== "README.md")
            records.set(
                basename(file, ".md"),
                readFileSync(join(folder, file), "utf8"),
            );
    return records;
}

// ---- The set (rule 21) ------------------------------------------------------------------

/** A statement without case, punctuation and the shape of its lines. */
export function normalised(text: string): string {
    return words(text.toLowerCase().replace(/[^a-z0-9 ]/g, " ")).join(" ");
}

/** Two requirements that state the same: the same normalised words, or a similarity of the two texts above SAME_PERCENT. */
export function duplicateFaults(docs: ReadonlyMap<string, string>): string[] {
    const faults: string[] = [];
    const names = sorted(docs.keys());
    const texts = new Map(
        names.map((name) => [name, normalised(docs.get(name) ?? "")]),
    );
    names.forEach((first, at) => {
        for (const second of names.slice(at + 1)) {
            const a = texts.get(first) as string;
            const b = texts.get(second) as string;
            if (a === b || ratio(a, b) > SAME_PERCENT / 100)
                faults.push(`${first} and ${second} state the same`);
        }
    });
    return faults;
}

const sameQuantity = (a: Quantity, b: Quantity): boolean =>
    String(a.value) === String(b.value) && a.unit === b.unit;

/** A threshold of one name has one value and one unit wherever it is set, and a `min<X>` never exceeds a `max<X>` of the same unit. */
export function thresholdFaults(
    found: ReadonlyMap<string, ReadonlyMap<string, Quantity>>,
): string[] {
    const faults: string[] = [];
    const held = new Map<string, [string, Quantity][]>();
    for (const requirement of sorted(found.keys())) {
        const values = found.get(requirement) as ReadonlyMap<string, Quantity>;
        for (const name of sorted(values.keys())) {
            const sets = held.get(name) ?? [];
            sets.push([requirement, values.get(name) as Quantity]);
            held.set(name, sets);
        }
    }
    for (const name of sorted(held.keys())) {
        const sets = held.get(name) as [string, Quantity][];
        const [first] = sets;
        if (
            first !== undefined &&
            sets.some(([, q]) => !sameQuantity(q, first[1]))
        )
            faults.push(
                `${name} is set to different values: ${sets
                    .map(([r, q]) =>
                        `${r} = ${q.value} ${q.unit ?? ""}`.trimEnd(),
                    )
                    .join(", ")}`,
            );
    }
    for (const name of sorted(held.keys())) {
        if (!name.startsWith("min")) continue;
        const high = `max${name.slice(3)}`;
        for (const [requirement, low] of held.get(name) ?? [])
            for (const [other, top] of held.get(high) ?? [])
                if (
                    low.unit === top.unit &&
                    Number(low.value) > Number(top.value)
                )
                    faults.push(
                        `${name} (${requirement}) is above ${high} (${other})`,
                    );
    }
    return faults;
}

// ---- The baseline (rules 18 and 19) -----------------------------------------------------

function jsonText(value: unknown): string {
    if (Array.isArray(value)) return `[${value.map(jsonText).join(", ")}]`;
    if (value !== null && typeof value === "object") {
        const entries = Object.entries(value as Record<string, unknown>)
            .toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
            .map(([key, item]) => `${jsonText(key)}: ${jsonText(item)}`);
        return `{${entries.join(", ")}}`;
    }
    return JSON.stringify(value).replace(
        /[\u007f-\uffff]/g,
        (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`,
    );
}

type Fields = readonly Record<string, string>[];

/** The digest of what a requirement says: its statement, thresholds, assumptions, framed concerns, sources and attributes, never its status. */
export function requirementDigest(
    name: string,
    docs: ReadonlyMap<string, string>,
    foundThresholds: ReadonlyMap<string, ReadonlyMap<string, Quantity>>,
    heldAssumptions: ReadonlyMap<string, readonly Assumption[]>,
    framed: Framed,
    heldSources: ReadonlyMap<string, Fields>,
    fields: ReadonlyMap<string, Fields>,
): string {
    const thresholdOf: Record<string, unknown[]> = {};
    for (const key of sorted(foundThresholds.get(name)?.keys() ?? [])) {
        const quantity = foundThresholds.get(name)?.get(key) as Quantity;
        thresholdOf[key] = [quantity.value, quantity.unit];
    }
    const content = {
        statement: words(docs.get(name) ?? "").join(" "),
        thresholds: thresholdOf,
        assumptions: sorted(
            (heldAssumptions.get(name) ?? []).map((a) => a.doc),
        ),
        frames: sorted((framed.get(name) ?? []).map((c) => c ?? "")),
        sources: sorted((heldSources.get(name) ?? []).map(jsonText)),
        attributes: sorted(
            (fields.get(name) ?? []).map((f) =>
                jsonText(
                    Object.fromEntries(
                        Object.entries(f).filter(([key]) => key !== "status"),
                    ),
                ),
            ),
        ),
    };
    return createHash("sha256").update(jsonText(content), "utf8").digest("hex");
}

/** {requirement: status}; no status is proposed. */
export function statuses(
    found: ReadonlyMap<string, Fields>,
): Map<string, string> {
    return new Map(
        [...found].map(([name, held]) => [
            name,
            held[0]?.["status"] || "proposed",
        ]),
    );
}

/** The entries are exactly the baselined requirements, each with the digest of its text now; `decisions` are the ids of the decision records of the founder (null when there is no directory to look in). */
export function baselineFaults(
    status: ReadonlyMap<string, string>,
    digests: ReadonlyMap<string, string>,
    entries: Baseline,
    decisions: ReadonlySet<string> | null,
): string[] {
    const faults: string[] = [];
    const baselined = new Set(
        [...status].filter(([, s]) => s === "baselined").map(([n]) => n),
    );
    for (const name of sorted(baselined)) {
        const entry = entries.get(name);
        if (entry === undefined)
            faults.push(
                `${name}: baselined but not in ${BASELINE_FILE}: run ` +
                    "`mise run requirements:generate-lists -- --decision <decision id>`",
            );
        else if (entry.digest !== digests.get(name))
            faults.push(
                `${name}: changed since it was baselined: set its status to approved ` +
                    "or proposed, or baseline it again with a decision of the founder",
            );
    }
    for (const name of sorted(entries.keys()))
        if (!baselined.has(name))
            faults.push(`${name}: in ${BASELINE_FILE} but not baselined`);
    for (const name of sorted(entries.keys())) {
        const decision = entries.get(name)?.decision;
        if (!decision || !DECISION_ID.test(decision))
            faults.push(`${name}: the baseline entry has no decision id`);
        else if (decisions !== null && !decisions.has(decision))
            faults.push(
                `${name}: decision ${decision} is no record of the founder`,
            );
    }
    return faults;
}

/** The baseline changes only with a decision of the founder in the same change: `changed` are the paths the change touches, `decisionDir` where the decision records are. */
export function baselineChangeFaults(
    before: Baseline | null,
    after: Baseline,
    changed: ReadonlySet<string>,
    decisionDir: string,
): string[] {
    if (before === null) return [];
    const faults: string[] = [];
    const touched = new Set(
        [...changed].filter(
            (p) => p.startsWith(`${decisionDir}/`) && p.endsWith(".md"),
        ),
    );
    for (const name of sorted(after.keys())) {
        const entry = after.get(name) as BaselineEntry;
        const old = before.get(name);
        if (old?.digest !== entry.digest || old?.decision !== entry.decision) {
            const path = `${decisionDir}/${entry.decision}.md`;
            if (!touched.has(path))
                faults.push(
                    `${name}: its baseline entry changes without the decision record ` +
                        `${entry.decision} in the same change`,
                );
        }
    }
    if ([...before.keys()].some((n) => !after.has(n)) && touched.size === 0)
        faults.push(
            "an entry leaves the baseline without a decision record of the founder in the same change",
        );
    return faults;
}

export function parseBaseline(text: string): Map<string, BaselineEntry> {
    const data = parseToml(text) as { baselined?: Record<string, string>[] };
    return new Map(
        (data.baselined ?? []).map((e) => [
            e["requirement"] ?? "",
            { digest: e["digest"], decision: e["decision"] },
        ]),
    );
}

/** {requirement: {digest, decision}} of a baseline file; null when there is no file. */
export function readBaseline(path: string): Map<string, BaselineEntry> | null {
    return existsSync(path) ? parseBaseline(readFileSync(path, "utf8")) : null;
}

export function renderBaseline(entries: Baseline): string {
    const lines = [
        "# Generated by `mise run requirements:generate-lists`; never edited by hand.",
        "# The requirements with the status baselined, each with the digest of its text and the",
        "# decision of the founder that baselined it (requirements/requirements-model.md, rule 19).",
        "# It changes only in a pull request that carries that decision record.",
    ];
    for (const name of sorted(entries.keys())) {
        const entry = entries.get(name) as BaselineEntry;
        lines.push(
            "",
            "[[baselined]]",
            `requirement = "${name}"`,
            `digest = "${entry.digest}"`,
            `decision = "${entry.decision}"`,
        );
    }
    return `${lines.join("\n")}\n`;
}

/** The entries to write: every baselined requirement, the unchanged ones as they were, the others under `decision`; throws when one needs a decision and has none. */
export function nextBaseline(
    status: ReadonlyMap<string, string>,
    digests: ReadonlyMap<string, string>,
    entries: Baseline | null,
    decision: string | null,
): Map<string, BaselineEntry> {
    const written = new Map<string, BaselineEntry>();
    for (const name of sorted(
        [...status].filter(([, s]) => s === "baselined").map(([n]) => n),
    )) {
        const old = entries?.get(name);
        if (old !== undefined && old.digest === digests.get(name))
            written.set(name, old);
        else if (decision)
            written.set(name, { digest: digests.get(name), decision });
        else
            throw new Error(
                `${name} is new or changed in the baseline: pass --decision`,
            );
    }
    return written;
}

function readList(path: string, key: string): string[] | null {
    if (!existsSync(path)) return null;
    const data = parseToml(readFileSync(path, "utf8")) as Record<
        string,
        unknown
    >;
    return (data[key] as string[] | undefined) ?? [];
}

export const readUnframed = (path: string): string[] | null =>
    readList(path, "unframed");
export const readInspections = (path: string): string[] | null =>
    readList(path, "inspections");

export function renderInspections(names: readonly string[]): string {
    const lines = [
        "# Generated by `mise run requirements:generate-lists`; the list only shrinks.",
        "# The verifications that are no test (requirements/requirements-model.md, rule 20) whose",
        "# record waits for a real act of inspection, analysis or demonstration. A name leaves",
        "# the list when its record is written; none is added.",
        ...(names.length > 0
            ? ["inspections = [", ...names.map((n) => `  "${n}",`), "]"]
            : ["inspections = []"]),
    ];
    return `${lines.join("\n")}\n`;
}

export function renderUnframed(names: readonly string[]): string {
    const lines = [
        "# Generated by `mise run requirements:generate-lists`; the list only shrinks.",
        "# The requirements that existed before the rule that a requirement frames a concern",
        "# (requirements/requirements-model.md, rule 16) and frame none yet. A requirement leaves",
        "# the list when it frames a concern; none is added.",
        "unframed = [",
        ...names.map((n) => `  "${n}",`),
        "]",
    ];
    return `${lines.join("\n")}\n`;
}

// ---- Reading the repository -------------------------------------------------------------

function git(root: string, ...args: string[]): string | null {
    const done = spawnSync("git", args, { cwd: root, encoding: "utf8" });
    return done.status === 0 ? done.stdout : null;
}

/** The revision the change started from, or null. */
export function baseRevision(
    root: string,
    given?: string | null,
): string | null {
    const candidate =
        given || process.env["REQUIREMENTS_BASE_REF"] || "origin/main";
    const merged = git(root, "merge-base", "HEAD", candidate);
    return merged ? merged.trim() : null;
}

/** The paths, relative to the root of the repository, that the change touches. */
export function changedPaths(root: string, base: string): Set<string> {
    const listed = git(root, "diff", "--name-only", "--no-renames", base, "--");
    const untracked = git(
        root,
        "ls-files",
        "--full-name",
        "--others",
        "--exclude-standard",
    );
    return new Set([...words(listed ?? ""), ...words(untracked ?? "")]);
}

/** A path relative to the root of the git repository. */
export function repositoryPath(root: string, path: string): string {
    const top = resolve(
        (git(root, "rev-parse", "--show-toplevel") ?? "").trim(),
    );
    return relative(top, resolve(path)).split("\\").join("/");
}

/** The content of a file at a revision, or null when it did not exist. */
export function textAt(
    root: string,
    base: string,
    path: string,
): string | null {
    return git(root, "show", `${base}:${repositoryPath(root, path)}`);
}

export function decisionIds(folder: string): Set<string> | null {
    if (!existsSync(folder) || !statSync(folder).isDirectory()) return null;
    return new Set(
        readdirSync(folder)
            .filter((f) => f.endsWith(".md"))
            .map((f) => basename(f, ".md")),
    );
}

export function modelFacts(model: Model) {
    const docs = requirementDocs(model);
    const found = characteristics(model) as Map<string, Fields>;
    const framed = framedConcerns(model);
    const held = assumptions(model);
    const foundThresholds = thresholds(model);
    const heldSources = sources(model) as Map<string, Fields>;
    const digests = new Map(
        [...docs.keys()].map((name) => [
            name,
            requirementDigest(
                name,
                docs,
                foundThresholds,
                held,
                framed,
                heldSources,
                found,
            ),
        ]),
    );
    return { docs, found, framed, held, thresholds: foundThresholds, digests };
}

const statusInput = (
    found: ReadonlyMap<string, Fields>,
    names: Iterable<string>,
): Map<string, Fields> =>
    new Map([...names].map((n) => [n, found.get(n) ?? []]));

export function runCheck(
    root: string,
    modelDir: string,
    decisionDir: string,
    base: string | null = null,
    today: Date = new Date(),
    out: (line: string) => void = console.log,
    err: (line: string) => void = console.error,
    built: ExportOptions = {},
): number {
    const model = exportModel(modelDir, { root, ...built });
    const folder = join(root, modelDir);
    const facts = modelFacts(model);
    const requirements = new Set(facts.docs.keys());
    const unframed = readUnframed(join(folder, UNFRAMED_FILE)) ?? [];
    const inspections = readInspections(join(folder, INSPECTIONS_FILE)) ?? [];
    const entries = readBaseline(join(folder, BASELINE_FILE)) ?? new Map();
    const faults: Record<string, string[]> = {
        concerns: concernFaults(concerns(model), facts.framed),
        framing: framingFaults(requirements, facts.framed, new Set(unframed)),
        assumptions: assumptionFaults(facts.held),
        methods: methodFaults(
            verificationMethods(model),
            verifications(model),
            readRecords(join(folder, "records")),
            today,
            inspections,
        ),
        duplicates: duplicateFaults(facts.docs),
        thresholds: thresholdFaults(facts.thresholds),
        baseline: baselineFaults(
            statuses(statusInput(facts.found, requirements)),
            facts.digests,
            entries,
            decisionIds(decisionDir),
        ),
    };
    const revision = baseRevision(root, base);
    if (revision === null)
        out(
            "requirements:check-set: note: no base revision: the lists are not compared with the base",
        );
    else {
        const listAt = (file: string, key: string): string[] | null => {
            const text = textAt(root, revision, join(folder, file));
            return text
                ? (((parseToml(text) as Record<string, unknown>)[key] as
                      string[] | undefined) ?? [])
                : null;
        };
        faults["growth"] = growthFaults(
            listAt(UNFRAMED_FILE, "unframed"),
            unframed,
            UNFRAMED_FILE,
        );
        faults["inspections-growth"] = growthFaults(
            listAt(INSPECTIONS_FILE, "inspections"),
            inspections,
            INSPECTIONS_FILE,
        );
        const old = textAt(root, revision, join(folder, BASELINE_FILE));
        faults["baseline-change"] = baselineChangeFaults(
            old ? parseBaseline(old) : null,
            entries,
            changedPaths(root, revision),
            repositoryPath(root, decisionDir),
        );
    }
    let count = 0;
    for (const [area, lines] of Object.entries(faults))
        for (const line of lines) {
            count += 1;
            err(`requirements:check-set: ${area}: ${line}`);
        }
    return count > 0 ? 1 : 0;
}

export function runGenerate(
    root: string,
    modelDir: string,
    decision: string | null,
    write: (path: string, text: string) => void,
    err: (line: string) => void = console.error,
): number {
    const model = exportModel(modelDir, { root });
    const folder = join(root, modelDir);
    const facts = modelFacts(model);
    const requirements = new Set(facts.docs.keys());
    write(
        join(folder, UNFRAMED_FILE),
        renderUnframed(
            nextUnframed(
                requirements,
                facts.framed,
                readUnframed(join(folder, UNFRAMED_FILE)),
            ),
        ),
    );
    write(
        join(folder, INSPECTIONS_FILE),
        renderInspections(
            nextInspections(
                verificationMethods(model),
                readRecords(join(folder, "records")),
                readInspections(join(folder, INSPECTIONS_FILE)),
            ),
        ),
    );
    try {
        const status = statuses(statusInput(facts.found, requirements));
        write(
            join(folder, BASELINE_FILE),
            renderBaseline(
                nextBaseline(
                    status,
                    facts.digests,
                    readBaseline(join(folder, BASELINE_FILE)),
                    decision,
                ),
            ),
        );
    } catch (error) {
        err(`requirements:generate-lists: ${(error as Error).message}`);
        return 1;
    }
    return 0;
}
