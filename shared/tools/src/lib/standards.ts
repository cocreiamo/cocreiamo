// The standards of the organization: the core, the skills and charters, the learnings register and the
// review at each promotion (R15 to R27), the one-way doors, the postmortems and the closed incidents.
// The quality of a standard (one fact one home, a rule that says what and why) is judged by the review
// of a model (skills/reviewing-standards/SKILL.md), not here; these are the checks that can be
// deterministic. Each is a function of the fields or the text it is given and returns its faults.
import { FileError, parseTomlText } from "../../../core/src/index.ts";
import type { Fields } from "./front-matter.ts";
import { frontMatter, has, listOf, mapOf, textOf } from "./front-matter.ts";

const DATE = /^\d{4}-\d{2}-\d{2}$/;

function quoted(items: readonly string[]): string {
    return `[${items.map((i) => `'${i}'`).join(", ")}]`;
}

// ---- R15: the core stays within its budget -----------------------------------------

/** An alert, not a fault: the context every session loads is over its threshold. */
export function coreSizeAlerts(size: number, maxBytes: number): string[] {
    return size > maxBytes
        ? [`${String(size)} bytes, over ${String(maxBytes)}`]
        : [];
}

// ---- R16: every core line names what enforces it -----------------------------------

const ENFORCERS: ReadonlySet<string> = new Set([
    "brief",
    "hand-back",
    "postmortem",
    "pull request",
    "promotion",
    "check",
    "model",
]);
const ENFORCED = /^- .+ \(enforced: ([a-z -]+(?:, [a-z -]+)*)\)$/;

/** A rule line (starting with `- `) that is too long, that does not end with `(enforced: <enforcer>, ...)` or that names an unknown enforcer; and a core with no rule line. */
export function coreLineFaults(text: string, maxLineBytes: number): string[] {
    const lines = text.split("\n").filter((line) => line.startsWith("- "));
    const faults = lines.length > 0 ? [] : ["the core has no rule line"];
    for (const line of lines) {
        if (Buffer.byteLength(line) > maxLineBytes)
            faults.push(
                `over ${String(maxLineBytes)} bytes: ${line.slice(0, 40)}`,
            );
        const match = ENFORCED.exec(line);
        if (match === null) {
            faults.push(`names no enforcer: ${line.slice(0, 40)}`);
            continue;
        }
        const unknown = (match[1] ?? "")
            .split(", ")
            .filter((e) => !ENFORCERS.has(e))
            .toSorted();
        if (unknown.length > 0)
            faults.push(
                `unknown enforcer ${quoted(unknown)}: ${line.slice(0, 40)}`,
            );
    }
    return faults;
}

// ---- R17, R18, R20: the learnings register -----------------------------------------

const LEARNING_FIELDS = [
    "id",
    "date",
    "observed_by",
    "observed",
    "evidence",
    "proposed_home",
    "status",
] as const;
/** Roles that observe: never a person. */
export const ROLES: ReadonlySet<string> = new Set([
    "author",
    "reviewer",
    "copilot",
    "platform",
    "product",
    "anima-team",
]);
const HOMES: readonly string[] = [
    "skill",
    "charter",
    "template",
    "check",
    "gap",
    "register",
    "decision",
    "postmortem",
    "core",
];
const STATUS =
    /^(captured|promoted to \S+ at (?:[0-9a-f]{7,40}|#\d+)|rejected: .+)$/;

/** Faults of one learning's fields (null without front matter). */
export function learningFaults(fields: Fields | null): string[] {
    if (fields === null) return ["no front matter"];
    const missing = LEARNING_FIELDS.filter((k) => !has(fields, k)).map(
        (k) => `missing field ${k}`,
    );
    if (missing.length > 0) return missing;
    const faults: string[] = [];
    const date = textOf(fields, "date");
    if (date === undefined || !DATE.test(date))
        faults.push(`date ${JSON.stringify(fields["date"])} is not YYYY-MM-DD`);
    const observedBy = textOf(fields, "observed_by");
    if (observedBy === undefined || !ROLES.has(observedBy))
        faults.push(
            `observed_by ${JSON.stringify(fields["observed_by"])} is not a role`,
        );
    if (listOf(fields, "evidence") === undefined)
        faults.push("evidence is not a list");
    const home =
        (textOf(fields, "proposed_home") ?? "").split(/[:,]/)[0]?.trim() ?? "";
    if (!HOMES.includes(home))
        faults.push(
            `proposed_home '${home}' is not one of ${quoted([...HOMES].toSorted())}`,
        );
    const status = textOf(fields, "status");
    if (status === undefined || !STATUS.test(status))
        faults.push(`status ${JSON.stringify(fields["status"])} is not valid`);
    return faults;
}

/** entries: (file stem, id). The id is the file name; none repeats. */
export function idFaults(
    entries: readonly (readonly [string, string | undefined])[],
): string[] {
    const faults = entries
        .filter(([stem, id]) => stem !== id)
        .map(([stem, id]) => `${stem}: id is ${JSON.stringify(id)}`);
    const ids = entries.map(([, id]) => id);
    for (const id of [...new Set(ids)].toSorted()) {
        if (ids.filter((other) => other === id).length > 1)
            faults.push(`id ${String(id)} repeats`);
    }
    return faults;
}

/** learnings: id to (date, status). A learning still captured after more reports dated after it than the limit. */
export function staleFaults(
    learnings: ReadonlyMap<string, readonly [string, string]>,
    reportDates: readonly string[],
    maxReports: number,
): string[] {
    return [...learnings]
        .toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
        .flatMap(([id, [date, status]]) => {
            if (status !== "captured") return [];
            const n = reportDates.filter((d) => d > date).length;
            return n > maxReports
                ? [`${id} stays captured through ${String(n)} reports`]
                : [];
        });
}

// ---- R19: a review report for every promotion --------------------------------------

const REVIEWABLE =
    /^(agents\/[^/]+\.md|skills\/[^/]+\/SKILL\.md|references\/templates\/[^/]+\.md)$/;

/** promotions: tag to the files of the tree at the tag; reports: tag to the files the report says it reviewed. Every promotion has a report and the report names every standard file the tree had at the promotion. */
export function reportFaults(
    promotions: ReadonlyMap<string, ReadonlySet<string>>,
    reports: ReadonlyMap<string, ReadonlySet<string>>,
): string[] {
    const faults: string[] = [];
    for (const [tag, files] of [...promotions].toSorted(([a], [b]) =>
        a < b ? -1 : a > b ? 1 : 0,
    )) {
        const reviewed = reports.get(tag);
        if (reviewed === undefined) {
            faults.push(`${tag}: no review report`);
            continue;
        }
        for (const file of [...files]
            .filter((f) => REVIEWABLE.test(f))
            .toSorted())
            if (!reviewed.has(file))
                faults.push(`${tag}: report does not name ${file}`);
    }
    return faults;
}

// ---- R21: skills and charters ------------------------------------------------------

const SKILL_METADATA = ["family", "paths"];
const SKILL_FAMILIES = ["organization", "technology"];
export const SKILL_SECTIONS: readonly string[] = [
    "## Use this when",
    "## Rules",
    "## Questions to answer before proposing",
    "## Where the result goes",
];
const SOURCES_HEADING = "## Sources";
const SOURCE_ENTRY =
    /^- https?:\/\/\S+: .+ Read \d{4}-\d{2}-\d{2}, .*version \S.*\.$/;
const CHARTER_KEYS = [
    "name",
    "description",
    "kind",
    "status",
    "model-class",
    "tools",
    "skills",
];
const CHARTER_REQUIRED = CHARTER_KEYS.filter((k) => k !== "skills");
const ROLE_KEYS = [
    "name",
    "description",
    "kind",
    "model-class",
    "tools",
    "skills",
];
const ROLE_REQUIRED = ROLE_KEYS.filter((k) => k !== "skills");
const ENVIRONMENT_KEYS = ["name", "description", "kind"];

function keysWithin(
    fields: Fields | null,
    required: readonly string[],
    allowed: readonly string[],
): fields is Fields {
    if (fields === null) return false;
    const keys = Object.keys(fields);
    return (
        required.every((k) => keys.includes(k)) &&
        keys.every((k) => allowed.includes(k))
    );
}

/** The entries of `## Sources`: a URL, what it covers, the day read and the version of the tool (skills/writing-standards/SKILL.md, rule 21). */
export function sourceEntryFaults(text: string): string[] {
    const section = text.split(`${SOURCES_HEADING}\n`)[1] ?? "";
    const lines = section.split("\n").filter((line) => line.trim() !== "");
    const faults = lines
        .filter((line) => !SOURCE_ENTRY.test(line))
        .map((line) => `Sources entry is malformed: ${JSON.stringify(line)}`);
    if (faults.length > 0) return faults;
    return lines.length > 0 ? [] : ["Sources lists no page"];
}

/** The own rules of a skill of the organization: the metadata it keeps, its family, its sections and its size. The open format itself is `skillsFollowTheOpenFormat`. */
export function skillFaults(stem: string, text: string): string[] {
    const fields = frontMatter(text);
    const metadata = mapOf(fields, "metadata");
    if (
        metadata === undefined ||
        Object.keys(metadata).toSorted().join() !==
            [...SKILL_METADATA].toSorted().join()
    )
        return [
            `metadata keys are not ${SKILL_METADATA.toSorted().join(", ")}`,
        ];
    const familyValue = metadata["family"];
    const family = typeof familyValue === "string" ? familyValue : "";
    const faults: string[] = [];
    if (!SKILL_FAMILIES.includes(family)) faults.push(`family '${family}'`);
    else if ((family === "technology") !== stem.startsWith("using-"))
        faults.push(
            `family '${family}': a skill named using-<tool> is a technology skill, and only such a skill is`,
        );
    const headings = text.split("\n").filter((line) => line.startsWith("## "));
    const technology = family === "technology";
    const sourced = headings.includes(SOURCES_HEADING);
    const expected = [
        ...SKILL_SECTIONS,
        ...(technology || sourced ? [SOURCES_HEADING] : []),
    ];
    if (headings.join("\n") !== expected.join("\n"))
        faults.push(`sections are ${quoted(headings)}`);
    if (sourced) faults.push(...sourceEntryFaults(text));
    return faults;
}

export function charterFaults(stem: string, text: string): string[] {
    const fields = frontMatter(text);
    if (!keysWithin(fields, CHARTER_REQUIRED, CHARTER_KEYS))
        return [
            `front matter keys are not ${[...CHARTER_KEYS].toSorted().join(", ")}`,
        ];
    const faults: string[] = [];
    if (fields["name"] !== stem)
        faults.push(
            `name ${JSON.stringify(fields["name"])} is not the file name`,
        );
    if (fields["kind"] !== "charter")
        faults.push(`kind ${JSON.stringify(fields["kind"])}`);
    const status = textOf(fields, "status");
    if (status !== "draft" && status !== "reviewed")
        faults.push(`status ${JSON.stringify(fields["status"])}`);
    return faults;
}

export type Kind = "role" | "model" | "environment" | "principal";

/** A role or an environment profile: its front matter keys, the name of the file and the kind. */
export function kindedFaults(stem: string, text: string, kind: Kind): string[] {
    const fields = frontMatter(text);
    const [keys, required] =
        kind === "role"
            ? [ROLE_KEYS, ROLE_REQUIRED]
            : kind === "model"
              ? [[...ENVIRONMENT_KEYS, "status"], ENVIRONMENT_KEYS]
              : [ENVIRONMENT_KEYS, ENVIRONMENT_KEYS];
    if (!keysWithin(fields, required, keys))
        return [`front matter keys are not ${[...keys].toSorted().join(", ")}`];
    const faults: string[] = [];
    if (fields["name"] !== stem)
        faults.push(
            `name ${JSON.stringify(fields["name"])} is not the file name`,
        );
    if (fields["kind"] !== kind)
        faults.push(`kind ${JSON.stringify(fields["kind"])} is not ${kind}`);
    return faults;
}

// ---- R22: the register of the founder's decisions ----------------------------------

export const AWAITING = "awaiting-confirmation";
const DECISION_FIELDS = [
    "id",
    "date",
    "decided",
    "supersedes",
    "applied_in",
    "recorded_by",
] as const;
const SOURCE =
    /^(the copilot, \d{4}-\d{2}-\d{2}, to be reviewed by the founder|learning: \d{4}-\d{2}-\d{2}-[a-z0-9-]+)$/;
const GRANTS = ["authorises", "scope", "class", "end"] as const;
export const ALTERNATIVES_FROM = "2026-12-04";

/** A record carries exactly one of `words` (the founder's own words: an authorisation, a reservation, a change of direction) and `source` (a rule that the agents wrote: the learning that observed it, or the copilot, dated, to be reviewed); a record that grants anything carries the founder's words. */
export function sourceFaults(fields: Fields): string[] {
    const hasWords = has(fields, "words");
    const hasSource = has(fields, "source");
    if (hasWords === hasSource)
        return ["carries neither or both of `words` and `source`"];
    const source = textOf(fields, "source") ?? "";
    if (hasSource && !SOURCE.test(source))
        return [
            `source ${JSON.stringify(fields["source"])} is not a learning or the copilot`,
        ];
    if (hasSource && GRANTS.some((k) => has(fields, k)))
        return [
            "a record that grants an authorisation carries the founder's words",
        ];
    return [];
}

/** Faults of one decision: every field, the words or the source, the id of the file name, a date, a role as recorder, a list of places it was applied, and a supersedes that is none or a decision of the register. */
export function decisionFaults(
    fields: Fields | null,
    stem: string,
    known: ReadonlySet<string>,
): string[] {
    if (fields === null) return ["no front matter"];
    const missing = DECISION_FIELDS.filter((k) => !has(fields, k)).map(
        (k) => `missing field ${k}`,
    );
    if (missing.length > 0) return missing;
    const faults = sourceFaults(fields);
    if (fields["id"] !== stem)
        faults.push(`id ${JSON.stringify(fields["id"])} is not the file name`);
    const date = textOf(fields, "date") ?? "";
    if (!DATE.test(date))
        faults.push(`date ${JSON.stringify(fields["date"])} is not YYYY-MM-DD`);
    const recordedBy = textOf(fields, "recorded_by");
    if (recordedBy === undefined || !ROLES.has(recordedBy))
        faults.push(
            `recorded_by ${JSON.stringify(fields["recorded_by"])} is not a role`,
        );
    const status = fields["status"] ?? AWAITING;
    if (status !== AWAITING)
        faults.push(
            `status ${JSON.stringify(status)} is not '${AWAITING}' or absent`,
        );
    if (listOf(fields, "applied_in") === undefined)
        faults.push("applied_in is not a list");
    const alternatives = fields["alternatives"];
    if (alternatives === undefined && date >= ALTERNATIVES_FROM)
        faults.push(
            "a record from the form of alternatives has no `alternatives`",
        );
    if (
        alternatives !== undefined &&
        (!Array.isArray(alternatives) ||
            alternatives.length === 0 ||
            !alternatives.every(
                (a: unknown) => typeof a === "string" && a !== "",
            ))
    )
        faults.push("alternatives is not a list of options considered");
    const supersedes = textOf(fields, "supersedes");
    if (
        supersedes !== "none" &&
        (supersedes === undefined || !known.has(supersedes))
    )
        faults.push(
            `supersedes ${JSON.stringify(fields["supersedes"])} is not a decision`,
        );
    return faults;
}

// ---- R23: the commit moment cannot exceed its budget -------------------------------

/** The call of the check workflow shall pass `timeout-minutes`, within the budget. */
export function timeoutFaults(
    workflow: string,
    budgetSeconds: number,
): string[] {
    const match = /^\s+timeout-minutes:\s*(\d+)\s*$/m.exec(workflow);
    if (match?.[1] === undefined) return ["the call passes no timeout-minutes"];
    return Number(match[1]) * 60 > budgetSeconds
        ? [
              `${match[1]} minutes exceed the budget of ${String(budgetSeconds)} s`,
          ]
        : [];
}

// ---- R24, R25: the one-way doors ---------------------------------------------------

/** One door of standards/one-way-doors.toml. Every field is optional here: that a door lacks one is a fault the check reports, not a failure of the reader. */
export interface Door {
    readonly id?: string;
    readonly kind?: string;
    readonly irreversible_because?: string;
    readonly recognise?: readonly string[];
    readonly example?: string;
    readonly instead?: string;
    readonly methods?: readonly string[];
    readonly method_endpoint?: string;
    readonly excluded_endpoint?: string;
}

export const DOOR_IDS: readonly string[] = [
    "publish",
    "visibility",
    "delete",
    "settings",
    "apply-live",
    "outside-people",
    "history",
];
const DOOR_FIELDS = [
    "id",
    "kind",
    "irreversible_because",
    "recognise",
    "example",
    "instead",
] as const;

function optionalString(
    file: string,
    field: string,
    value: unknown,
): string | undefined {
    if (value === undefined) return undefined;
    if (typeof value !== "string")
        throw new FileError(file, field, "must be a string");
    return value;
}

function optionalStrings(
    file: string,
    field: string,
    value: unknown,
): readonly string[] | undefined {
    if (value === undefined) return undefined;
    if (!Array.isArray(value) || value.some((i) => typeof i !== "string"))
        throw new FileError(file, field, "must be a list of strings");
    return value as string[];
}

/** Reads `[[door]]` entries; a field of the wrong type is a FileError naming the door and the field. */
export function readDoors(file: string, text: string): Door[] {
    const parsed = parseTomlText(file, text);
    const doors =
        typeof parsed === "object" && parsed !== null
            ? (parsed as Record<string, unknown>)["door"]
            : undefined;
    if (!Array.isArray(doors))
        throw new FileError(file, "door", "must be an array of tables");
    return doors.map((entry: unknown, index: number) => {
        if (typeof entry !== "object" || entry === null || Array.isArray(entry))
            throw new FileError(
                file,
                `door[${String(index)}]`,
                "must be a table",
            );
        const table = entry as Record<string, unknown>;
        const at = (name: string): string => `door[${String(index)}].${name}`;
        const door: Door = {
            ...pick("id", optionalString(file, at("id"), table["id"])),
            ...pick("kind", optionalString(file, at("kind"), table["kind"])),
            ...pick(
                "irreversible_because",
                optionalString(
                    file,
                    at("irreversible_because"),
                    table["irreversible_because"],
                ),
            ),
            ...pick(
                "recognise",
                optionalStrings(file, at("recognise"), table["recognise"]),
            ),
            ...pick(
                "example",
                optionalString(file, at("example"), table["example"]),
            ),
            ...pick(
                "instead",
                optionalString(file, at("instead"), table["instead"]),
            ),
            ...pick(
                "methods",
                optionalStrings(file, at("methods"), table["methods"]),
            ),
            ...pick(
                "method_endpoint",
                optionalString(
                    file,
                    at("method_endpoint"),
                    table["method_endpoint"],
                ),
            ),
            ...pick(
                "excluded_endpoint",
                optionalString(
                    file,
                    at("excluded_endpoint"),
                    table["excluded_endpoint"],
                ),
            ),
        };
        return door;
    });
}

function pick<K extends string, V>(
    key: K,
    value: V | undefined,
): Partial<Record<K, V>> {
    return value === undefined ? {} : ({ [key]: value } as Record<K, V>);
}

const FLAGS_WITH_VALUE: ReadonlySet<string> = new Set([
    "-X",
    "--method",
    "-f",
    "-F",
    "--field",
    "--raw-field",
    "-H",
    "--header",
    "-q",
    "--jq",
    "--input",
    "--hostname",
]);
const SHORT_FLAGS_WITH_VALUE = "XfFHq";

/** The words of a line as a POSIX shell splits them (quotes removed, backslash escapes), or null when a quote or an escape is left open (`shlex.split` raising). */
export function shellSplit(line: string): string[] | null {
    const words: string[] = [];
    let current = "";
    let inWord = false;
    let at = 0;
    while (at < line.length) {
        const char = line.charAt(at);
        at += 1;
        if (char === " " || char === "\t" || char === "\n" || char === "\r") {
            if (inWord) words.push(current);
            current = "";
            inWord = false;
        } else if (char === "'") {
            const end = line.indexOf("'", at);
            if (end === -1) return null;
            current += line.slice(at, end);
            at = end + 1;
            inWord = true;
        } else if (char === '"') {
            inWord = true;
            for (;;) {
                if (at >= line.length) return null;
                const inner = line.charAt(at);
                at += 1;
                if (inner === '"') break;
                if (inner === "\\") {
                    if (at >= line.length) return null;
                    const next = line.charAt(at);
                    at += 1;
                    current +=
                        next === '"' || next === "\\" ? next : `\\${next}`;
                } else current += inner;
            }
        } else if (char === "\\") {
            if (at >= line.length) return null;
            current += line.charAt(at);
            at += 1;
            inWord = true;
        } else {
            current += char;
            inWord = true;
        }
    }
    if (inWord) words.push(current);
    return words;
}

/** The endpoint argument of a line that is exactly one `gh api` call, else undefined: no `&`, `;`, `|` or `#` on the line, so no second command and no comment. */
export function endpointOf(line: string): string | undefined {
    if (/[&;|#]/.test(line)) return undefined;
    let words = shellSplit(line);
    if (words === null) return undefined;
    if (words[0] === "run:") words = words.slice(1);
    if (words[0] !== "gh" || words[1] !== "api") return undefined;
    const positional: string[] = [];
    let skip = false;
    for (const word of words.slice(2)) {
        if (skip) skip = false;
        else if (FLAGS_WITH_VALUE.has(word)) skip = true;
        else if (!word.startsWith("-")) positional.push(word);
    }
    return positional.length === 1 ? positional[0] : undefined;
}

export interface ApiCall {
    readonly methods: readonly string[];
    readonly positional: readonly string[];
}

/** Each `gh api` call of a line, read from the words of the call as a shell splits them: the method from the flags (`-X`, `--method`, in any case, quoted, attached or `=`, or combined with short flags as `-iXDELETE`), the endpoint from the positional argument. Not seen: a call continued over several lines and a method held in a variable. */
export function ghApiCalls(line: string): ApiCall[] {
    const calls: ApiCall[] = [];
    for (const segment of line.split(/[;&|]+/)) {
        const words = shellSplit(segment);
        if (words === null) continue;
        const start = words.findIndex(
            (w, i) =>
                i < words.length - 1 && w === "gh" && words[i + 1] === "api",
        );
        if (start === -1) continue;
        const methods: string[] = [];
        const positional: string[] = [];
        let index = start + 2;
        while (index < words.length) {
            const word = words[index] ?? "";
            index += 1;
            if (word.startsWith("--")) {
                const equals = word.indexOf("=");
                const name = equals === -1 ? word : word.slice(0, equals);
                let value = equals === -1 ? "" : word.slice(equals + 1);
                if (name === "--method") {
                    if (equals === -1 && index < words.length) {
                        value = words[index] ?? "";
                        index += 1;
                    }
                    methods.push(value.toUpperCase());
                } else if (FLAGS_WITH_VALUE.has(name) && equals === -1)
                    index += 1;
            } else if (word.startsWith("-") && word.length > 1) {
                for (let position = 1; position < word.length; position += 1) {
                    const letter = word.charAt(position);
                    if (!SHORT_FLAGS_WITH_VALUE.includes(letter)) continue;
                    let value = word.slice(position + 1).replace(/^=+/, "");
                    if (value === "" && index < words.length) {
                        value = words[index] ?? "";
                        index += 1;
                    }
                    if (letter === "X") methods.push(value.toUpperCase());
                    break;
                }
            } else positional.push(word);
        }
        calls.push({ methods, positional });
    }
    return calls;
}

/** The door names the methods it recognises (`methods`) and, optionally, the endpoint they must reach (`method_endpoint`): judged on the parsed words of the call. */
export function methodDoorMatches(door: Door, line: string): boolean {
    const wanted = (door.methods ?? []).map((m) => m.toUpperCase());
    const pattern = door.method_endpoint;
    return ghApiCalls(line).some(
        ({ methods, positional }) =>
            wanted.some((m) => methods.includes(m)) &&
            (pattern === undefined ||
                positional.some((p) => new RegExp(pattern).test(p))),
    );
}

/** The door excludes a call whose own endpoint matches `excluded_endpoint` exactly: judged on the endpoint, never on the rest of the line. */
export function isExcluded(door: Door, line: string): boolean {
    const pattern = door.excluded_endpoint;
    if (pattern === undefined || pattern === "") return false;
    const endpoint = endpointOf(line);
    return (
        endpoint !== undefined && new RegExp(`^(?:${pattern})$`).test(endpoint)
    );
}

export interface DoorMatch {
    readonly door: string;
    readonly path: string;
}

/** The lines of `files` (path to text) that a door recognises; a comment line is not a command. */
export function doorMatches(
    doors: readonly Door[],
    files: ReadonlyMap<string, string>,
): DoorMatch[] {
    const found = new Map<string, DoorMatch>();
    for (const [path, text] of files) {
        for (const line of text.split("\n")) {
            if (line.trimStart().startsWith("#")) continue;
            for (const door of doors) {
                if (isExcluded(door, line)) continue;
                if (
                    methodDoorMatches(door, line) ||
                    (door.recognise ?? []).some((p) => new RegExp(p).test(line))
                ) {
                    const id = door.id ?? "";
                    found.set(`${id}:${path}`, { door: id, path });
                }
            }
        }
    }
    return [...found.values()];
}

export function unauthorised(
    matches: readonly DoorMatch[],
    authorised: ReadonlySet<string>,
): string[] {
    return matches
        .toSorted(
            (a, b) =>
                a.door.localeCompare(b.door) || a.path.localeCompare(b.path),
        )
        .filter(({ door, path }) => !authorised.has(`${door}:${path}`))
        .map(({ door, path }) => `${door}:${path} has no decision`);
}

/** The doors the decisions open: only a decision that carries the founder's `words` and is not awaiting confirmation; a record that an agent sourced opens none. */
export function authorisedDoors(
    decisions: Iterable<Fields | null>,
): Set<string> {
    const doors = new Set<string>();
    for (const fields of decisions) {
        if (
            fields === null ||
            fields["status"] === AWAITING ||
            !has(fields, "words")
        )
            continue;
        for (const door of listOf(fields, "authorises") ?? []) doors.add(door);
    }
    return doors;
}

export function doorFaults(doors: readonly Door[]): string[] {
    const faults: string[] = [];
    const ids = doors.map((d) => d.id ?? "undefined");
    if (
        ids.toSorted().join() !== [...DOOR_IDS].toSorted().join() ||
        ids.length !== new Set(ids).size
    )
        faults.push(
            `the doors are ${quoted(ids.toSorted())}, not ${quoted([...DOOR_IDS].toSorted())}`,
        );
    for (const door of doors) {
        const name = door.id;
        const missing = DOOR_FIELDS.filter((k) => !filled(door[k])).map(
            (k) => `${String(name)}: missing ${k}`,
        );
        faults.push(...missing);
        if (missing.length > 0) continue;
        let patterns: RegExp[];
        try {
            patterns = (door.recognise ?? []).map((p) => new RegExp(p));
        } catch (error) {
            faults.push(
                `${String(name)}: invalid pattern (${(error as Error).message})`,
            );
            continue;
        }
        const example = door.example ?? "";
        if (!patterns.some((p) => p.test(example)))
            faults.push(`${String(name)}: no pattern catches its example`);
    }
    return faults;
}

function filled(value: string | readonly string[] | undefined): boolean {
    return value !== undefined && value.length > 0;
}

// ---- A closed postmortem names its protection --------------------------------------

export const POSTMORTEM_FIELDS = ["state", "incident", "protection"] as const;
const POSTMORTEM_STATES = ["open", "closed"];
const WORK_STEM = /^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$/;

/** What is wrong with the front matter of a postmortem. That the record of the incident was written before the fix is for the review: no file shows the order. */
export function postmortemFaults(
    fields: Fields | null,
    workStems: ReadonlySet<string>,
): string[] {
    if (fields === null)
        return [`no front matter with ${POSTMORTEM_FIELDS.join(", ")}`];
    const faults = (["state", "incident"] as const)
        .filter((k) => !has(fields, k))
        .map((k) => `missing ${k}`);
    const state = textOf(fields, "state");
    if (state === undefined || !POSTMORTEM_STATES.includes(state))
        faults.push(
            `state is ${JSON.stringify(fields["state"])}, not one of ${quoted(POSTMORTEM_STATES)}`,
        );
    const incident = textOf(fields, "incident");
    if (incident !== undefined && incident !== "" && !workStems.has(incident))
        faults.push(`incident '${incident}' is no record of work/`);
    const protection = (textOf(fields, "protection") ?? "").trim();
    if (state === "closed") {
        if (protection === "")
            faults.push(
                "closed without a protection: name the work item, rule or check",
            );
        else if (WORK_STEM.test(protection) && !workStems.has(protection))
            faults.push(`protection '${protection}' is no record of work/`);
    }
    return faults;
}

// ---- A closed incident has a postmortem, a learning or a reason --------------------

const NO_POSTMORTEM =
    /^(?:- )?(?:[^\n]*?: )?no postmortem needed: \S+( \S+){2,}/im;

/** The closed incidents (work records of type incident, state done or dropped) that leave nothing behind: no postmortem names them, no learning cites them, and no line of their Log says `no postmortem needed:` with a reason of at least three words. An open incident is not yet due. incidents maps a file stem to (fields, text). */
export function closedIncidentFaults(
    incidents: ReadonlyMap<string, readonly [Fields | null, string]>,
    postmortemIncidents: ReadonlySet<string | undefined>,
    learningTexts: readonly string[],
): string[] {
    const faults: string[] = [];
    for (const [stem, [fields, text]] of [...incidents].toSorted(([a], [b]) =>
        a < b ? -1 : a > b ? 1 : 0,
    )) {
        if (textOf(fields, "type") !== "incident") continue;
        const state = textOf(fields, "state");
        if (state !== "done" && state !== "dropped") continue;
        if (postmortemIncidents.has(stem) || NO_POSTMORTEM.test(text)) continue;
        if (learningTexts.some((learning) => learning.includes(stem))) continue;
        faults.push(
            `${stem}: closed with no postmortem, no learning that cites it and no line \`no postmortem needed: <reason>\``,
        );
    }
    return faults;
}

// ---- R26: a standing authorisation has scope, class and end ------------------------

const END = /^(\d{4}-\d{2}-\d{2}|event: .+|until revoked)$/;

/** A decision that grants anything (a scope, a class, an end or a door it opens) carries all three of scope, class and a stated end. */
export function authorisationFaults(fields: Fields): string[] {
    const keys = ["scope", "class", "end"] as const;
    if (fields["status"] === AWAITING)
        return [...keys, "authorises"]
            .filter((k) => has(fields, k))
            .map(
                (k) =>
                    `a decision awaiting confirmation grants nothing: remove ${k}`,
            );
    if (![...keys, "authorises"].some((k) => has(fields, k))) return [];
    const faults = keys
        .filter((k) => !has(fields, k))
        .map((k) => `authorising decision without ${k}`);
    const end = textOf(fields, "end");
    if (has(fields, "end") && (end === undefined || !END.test(end)))
        faults.push(
            `end ${JSON.stringify(fields["end"])} is not a date, an event or until revoked`,
        );
    return faults;
}

// ---- R27: every line of the founder's profile names its evidence class -------------

const EVIDENCE = /\[(words|inferred)\]$/;

export function profileFaults(text: string): string[] {
    const profile = text.split("\n# The founder team")[0] ?? "";
    const lines = profile.split("\n").filter((line) => line.startsWith("- "));
    const faults = lines.length > 0 ? [] : ["the profile has no line"];
    for (const line of lines)
        if (!EVIDENCE.test(line))
            faults.push(`no evidence class: ${line.slice(0, 40)}`);
    return faults;
}
