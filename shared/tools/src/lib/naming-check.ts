// Every name of a repository belongs to a declared class and matches the formula of its class
// (skills/naming/SKILL.md, naming.toml).
//
// The organization's register is standards/naming.toml; a repository's own naming.toml, at its root,
// adds classes of its own and may only add a legacy form to a class of the organization.
import { existsSync, readFileSync, realpathSync, statSync } from "node:fs";
import { join } from "node:path";

import { capture, FileError, parseTomlText } from "../../../core/src/index.ts";
import {
    baseName,
    fullMatch,
    readTextOrNull,
    repositoryFiles,
} from "./tree-files.ts";

const REQUIRED = [
    "check",
    "counter_example",
    "discover",
    "example",
    "grammar",
    "max_length",
    "owner",
    "pattern",
    "scope",
] as const;
const OPTIONAL = [
    "accepted_names",
    "legacy_end",
    "legacy_max",
    "legacy_pattern",
] as const;
const ACCEPTED = /^[A-Za-z0-9_.-]+: \S.*$/;
const CHECKS = ["static", "live"] as const;
const ORGANIZATION_OWNERS = ["platform", "product"];
const CLASS_NAME = /^[a-z][a-z0-9]*(-[a-z0-9]+)*$/;
const END = /^(\d{4}-\d{2}-\d{2}|event: .+|until revoked)$/;
const LIVE_KINDS = [
    "gh:forks",
    "gh:org-secrets",
    "gh:org-variables",
    "gh:package-tags",
    "gh:pr-titles",
    "gh:repos",
    "git:branches",
    "git:subjects",
    "git:tags",
];
const DECLARE = "declare its class in naming.toml or rename it";

/** A live source that cannot be read here (no network, no token, no scope). */
export class Unavailable extends Error {}

/** A table of a register as it is read: the faults say what is wrong with it. */
export type RawTable = Readonly<Record<string, unknown>>;
export type RawClasses = Readonly<Record<string, RawTable>>;

/** A class of a register whose faults are all cleared. */
export type NamingClass = {
    readonly check: "static" | "live";
    readonly counter_example: string;
    readonly discover: string | readonly string[];
    readonly example: string;
    readonly grammar: string;
    readonly max_length: number;
    readonly owner: string;
    readonly pattern: string;
    readonly scope: string;
    readonly accepted_names?: readonly string[];
    readonly legacy_end?: string;
    readonly legacy_max?: number;
    readonly legacy_pattern?: string;
};
export type NamingClasses = Readonly<Record<string, NamingClass>>;

export interface Pending {
    readonly class?: unknown;
    readonly owner?: unknown;
    readonly reason?: unknown;
}

export interface Register {
    readonly classes: RawClasses;
    readonly pending: readonly Pending[];
}

/** A name found in a source, and where. */
export interface Member {
    readonly name: string;
    readonly where: string;
}

export interface ClassCount {
    members: number;
    legacy: number;
    faults: number;
}

function repr(value: unknown): string {
    if (typeof value === "string")
        return value.includes("'") && !value.includes('"')
            ? `"${value}"`
            : `'${value.replaceAll("\\", "\\\\").replaceAll("'", "\\'")}'`;
    return String(value);
}

function isRecord(value: unknown): value is Record<string, unknown> {
    return typeof value === "object" && value !== null && !Array.isArray(value);
}

function isCount(value: unknown): value is number {
    return typeof value === "number" && Number.isInteger(value);
}

/** The anchored regular expressions of a register are tested from the start of the name. */
const compiled = new Map<string, RegExp>();
function regexp(pattern: string): RegExp {
    let found = compiled.get(pattern);
    if (found === undefined) {
        found = new RegExp(pattern);
        compiled.set(pattern, found);
    }
    return found;
}

function compiles(pattern: unknown): RegExp | null {
    if (typeof pattern !== "string") return null;
    try {
        return new RegExp(pattern);
    } catch {
        return null;
    }
}

function why(pattern: unknown): string {
    try {
        RegExp(String(pattern));
        return "";
    } catch (error) {
        return (error as Error).message;
    }
}

// ---- The register ------------------------------------------------------------------

/** The classes and the pending entries of a register file. */
export function readRegister(path: string): Register {
    const data = parseTomlText(path, readFileSync(path, "utf8"));
    if (!isRecord(data)) throw new FileError(path, "", "is not a table");
    const { pending = [], ...rest } = data;
    if (!Array.isArray(pending))
        throw new FileError(path, "pending", "must be an array of tables");
    const classes: Record<string, RawTable> = {};
    for (const [name, table] of Object.entries(rest)) {
        if (!isRecord(table))
            throw new FileError(path, name, "must be a table");
        classes[name] = table;
    }
    return {
        classes,
        pending: pending.filter(isRecord).map((entry) => ({ ...entry })),
    };
}

export function isLive(source: string): boolean {
    return source.startsWith("git:") || source.startsWith("gh:");
}

export function sources(declared: string | readonly string[]): string[] {
    return typeof declared === "string" ? [declared] : [...declared];
}

function sourcesOfRaw(declared: unknown): string[] {
    if (typeof declared === "string") return [declared];
    if (Array.isArray(declared))
        return declared.map((source: unknown) => String(source));
    return [];
}

/** The legacy fields of a table go together and say how many remain. */
export function legacyFieldFaults(where: string, table: RawTable): string[] {
    const faults: string[] = [];
    const pattern = table["legacy_pattern"];
    if (pattern !== undefined) {
        const reason = why(pattern);
        if (reason !== "")
            faults.push(
                `${where}: legacy_pattern does not compile (${reason})`,
            );
        if (
            typeof pattern !== "string" ||
            !pattern.startsWith("^") ||
            !pattern.endsWith("$")
        )
            faults.push(
                `${where}: legacy_pattern is not anchored with ^ and $`,
            );
    }
    const end = table["legacy_end"];
    if (end !== undefined && !END.test(String(end)))
        faults.push(
            `${where}: legacy_end is not a date, an event or until revoked`,
        );
    const accepted = table["accepted_names"];
    for (const item of Array.isArray(accepted) ? accepted : []) {
        if (typeof item !== "string" || !ACCEPTED.test(item))
            faults.push(
                `${where}: accepted name ${repr(item)} is not 'NAME: its consumer'`,
            );
    }
    const limit = table["legacy_max"];
    if (limit !== undefined && (!isCount(limit) || limit < 0))
        faults.push(`${where}: legacy_max is not a count`);
    return faults;
}

export function discoveryKnown(source: string): boolean {
    if (source.startsWith("glob:")) {
        const [path = "", derive] = source.slice(5).split("#", 2);
        return path !== "" && (derive === undefined || derive === "task");
    }
    if (source.startsWith("grep:")) {
        const rest = source.slice(5);
        const cut = rest.indexOf("#");
        if (cut === -1) return false;
        const path = rest.slice(0, cut);
        const pattern = rest.slice(cut + 1);
        return path !== "" && pattern !== "" && compiles(pattern) !== null;
    }
    return (
        source === "workflow:names" ||
        source === "workflow:jobs" ||
        LIVE_KINDS.includes(source)
    );
}

function tableFaults(where: string, table: RawTable, scope: string): string[] {
    const faults: string[] = [];
    if (table["scope"] !== scope)
        faults.push(
            `${where}: scope is ${repr(table["scope"])}, not ${repr(scope)}`,
        );
    const owner = table["owner"];
    if (
        owner === "" ||
        owner === undefined ||
        (scope === "organization" &&
            !ORGANIZATION_OWNERS.includes(String(owner)))
    )
        faults.push(`${where}: owner ${repr(owner)} is not valid`);
    const check = table["check"];
    if (!CHECKS.some((kind) => kind === check))
        faults.push(
            `${where}: check ${repr(check)} is not in ${CHECKS.join(", ")}`,
        );
    const length = table["max_length"];
    if (!isCount(length) || length < 1) {
        faults.push(`${where}: max_length is not a positive integer`);
        return faults;
    }
    for (const key of ["grammar", "example", "counter_example"]) {
        const value = table[key];
        if (typeof value !== "string" || value === "") {
            faults.push(`${where}: ${key} is empty`);
            return faults;
        }
    }
    const patterns: Record<string, RegExp> = {};
    for (const key of ["pattern", "legacy_pattern"]) {
        const value = table[key];
        if (value === undefined) continue;
        const found = compiles(value);
        if (found === null) {
            faults.push(`${where}: ${key} does not compile (${why(value)})`);
            return faults;
        }
        patterns[key] = found;
        const text = String(value);
        if (!(text.startsWith("^") && text.endsWith("$")))
            faults.push(`${where}: ${key} is not anchored with ^ and $`);
    }
    faults.push(...legacyFieldFaults(where, table));
    const legacyKeys = ["legacy_pattern", "legacy_end", "legacy_max"].map(
        (key) => key in table,
    );
    if (legacyKeys.some(Boolean) && !legacyKeys.every(Boolean))
        faults.push(
            `${where}: legacy_pattern, legacy_end and legacy_max go together`,
        );
    const listed = sourcesOfRaw(table["discover"]);
    for (const source of listed)
        if (!discoveryKnown(source))
            faults.push(`${where}: unknown discovery ${repr(source)}`);
    const live = listed.map(isLive);
    if (check === "live" && !live.every(Boolean))
        faults.push(`${where}: a live class discovers only from the platform`);
    if (check === "static" && live.every(Boolean))
        faults.push(`${where}: a static class has a source in the files`);
    const pattern = patterns["pattern"];
    if (pattern === undefined) return faults;
    const example = String(table["example"]);
    const counter = String(table["counter_example"]);
    if (!pattern.test(example))
        faults.push(`${where}: the example does not match the pattern`);
    if (example.length > length)
        faults.push(`${where}: the example is over max_length`);
    if (pattern.test(counter))
        faults.push(`${where}: the counter-example matches the pattern`);
    if (patterns["legacy_pattern"]?.test(counter) === true)
        faults.push(`${where}: the counter-example matches the legacy pattern`);
    return faults;
}

/**
 * Faults of a register: sorted, every field, a pattern that matches its example and not its
 * counter-example, a known discovery, a valid owner. In a repository's register, a table named like
 * a class of the organization only carries legacy fields.
 */
export function registerFaults(
    classes: RawClasses,
    pending: readonly Pending[],
    scope: "organization" | "repository",
    label = "naming.toml",
    organization: readonly string[] = [],
): string[] {
    const faults: string[] = [];
    const names = Object.keys(classes);
    if (names.join("\0") !== names.toSorted().join("\0"))
        faults.push(`${label}: the classes are not sorted by name`);
    for (const [name, table] of Object.entries(classes)) {
        const where = `${label}: [${name}]`;
        if (!CLASS_NAME.test(name))
            faults.push(`${where}: the class name is not kebab case`);
        if (organization.includes(name)) {
            const extra = Object.keys(table)
                .filter((key) => !(OPTIONAL as readonly string[]).includes(key))
                .toSorted();
            faults.push(
                ...extra.map(
                    (key) =>
                        `${where}: redeclares ${key} of a class of the organization`,
                ),
                ...legacyFieldFaults(where, table),
            );
            continue;
        }
        const missing = REQUIRED.filter((key) => !(key in table));
        faults.push(...missing.map((key) => `${where}: missing ${key}`));
        const known: readonly string[] = [...REQUIRED, ...OPTIONAL];
        faults.push(
            ...Object.keys(table)
                .filter((key) => !known.includes(key))
                .toSorted()
                .map((key) => `${where}: unknown field ${key}`),
        );
        if (missing.length > 0) continue;
        faults.push(...tableFaults(where, table, scope));
    }
    for (const entry of pending) {
        for (const key of ["class", "owner", "reason"] as const) {
            const value = entry[key];
            if (value === undefined || value === "" || value === null)
                faults.push(`${label}: [[pending]] without ${key}`);
        }
        if (typeof entry.class === "string" && entry.class in classes)
            faults.push(`${label}: ${entry.class} is pending and declared`);
    }
    return faults;
}

/**
 * The classes of the organization and of a repository together, and the faults of the merge: a
 * repository declares its own classes and only adds a legacy form to a class of the organization.
 */
export function mergeRegisters(
    organization: RawClasses,
    own: RawClasses,
): { merged: RawClasses; faults: string[] } {
    const merged: Record<string, RawTable> = {};
    for (const [name, table] of Object.entries(organization))
        merged[name] = { ...table };
    const faults: string[] = [];
    for (const [name, table] of Object.entries(own)) {
        if (name in organization) {
            const extra = Object.keys(table)
                .filter((key) => !(OPTIONAL as readonly string[]).includes(key))
                .toSorted();
            if (extra.length > 0)
                faults.push(
                    `naming.toml: [${name}] redeclares a class of the organization` +
                        ` (${extra.join(", ")}); only legacy_pattern and legacy_end may be added`,
                );
            else merged[name] = { ...merged[name], ...table };
        } else merged[name] = { ...table };
    }
    const sorted: Record<string, RawTable> = {};
    for (const name of Object.keys(merged).toSorted())
        sorted[name] = merged[name] ?? {};
    return { merged: sorted, faults };
}

/** A table whose faults are cleared, as a typed class; fails when it is not one. */
export function asClass(name: string, table: RawTable): NamingClass {
    const text = (key: string): string => {
        const value = table[key];
        if (typeof value !== "string")
            throw new FileError(
                "naming.toml",
                `${name}.${key}`,
                "must be a string",
            );
        return value;
    };
    const declared = table["discover"];
    const length = table["max_length"];
    const check = table["check"];
    if (!isCount(length))
        throw new FileError(
            "naming.toml",
            `${name}.max_length`,
            "must be an integer",
        );
    if (check !== "static" && check !== "live")
        throw new FileError(
            "naming.toml",
            `${name}.check`,
            "must be static or live",
        );
    if (
        typeof declared !== "string" &&
        !(
            Array.isArray(declared) &&
            declared.every((s) => typeof s === "string")
        )
    )
        throw new FileError(
            "naming.toml",
            `${name}.discover`,
            "must be a source or a list",
        );
    const accepted = table["accepted_names"];
    const end = table["legacy_end"];
    const limit = table["legacy_max"];
    const legacy = table["legacy_pattern"];
    return {
        check,
        counter_example: text("counter_example"),
        discover: declared as string | string[],
        example: text("example"),
        grammar: text("grammar"),
        max_length: length,
        owner: text("owner"),
        pattern: text("pattern"),
        scope: text("scope"),
        ...(Array.isArray(accepted)
            ? { accepted_names: accepted.map(String) }
            : {}),
        ...(end === undefined ? {} : { legacy_end: String(end) }),
        ...(isCount(limit) ? { legacy_max: limit } : {}),
        ...(typeof legacy === "string" ? { legacy_pattern: legacy } : {}),
    };
}

// ---- Discovery -----------------------------------------------------------------------

/** Everything under the root that git tracks or does not ignore: a directory is listed when a file is under it. */
export interface Entry {
    readonly path: string;
    readonly isDirectory: boolean;
}

export function walk(files: readonly string[]): Entry[] {
    const directories = new Set<string>();
    for (const file of files) {
        const parts = file.split("/");
        for (let i = 1; i < parts.length; i++)
            directories.add(parts.slice(0, i).join("/"));
    }
    return [
        ...[...directories]
            .toSorted()
            .map((path) => ({ path, isDirectory: true })),
        ...files.map((path) => ({ path, isDirectory: false })),
    ];
}

/** The command a file of mise-tasks/ is, or null for a helper (a file with an extension) and for the directory itself. */
export function taskName(path: string): string | null {
    const parts = path.split("/").slice(1);
    const last = parts.at(-1);
    if (last === undefined || last.includes(".")) return null;
    if (last === "_default") parts.pop();
    return parts.join(":") || null;
}

function workflowNames(
    root: string,
    entries: readonly Entry[],
    jobs: boolean,
): Member[] {
    const found: Member[] = [];
    for (const { path, isDirectory } of entries) {
        if (isDirectory || !fullMatch(path, ".github/workflows/*.y*ml"))
            continue;
        const text = readFileSync(join(root, path), "utf8");
        if (!jobs) {
            const match = /^name:\s*(.+?)\s*(?:#.*)?$/m.exec(text);
            if (match?.[1] !== undefined)
                found.push({
                    name: match[1].replace(/^["']+|["']+$/g, ""),
                    where: path,
                });
            continue;
        }
        const block = /^jobs:\s*\n((?:(?:[ \t].*)?\n)*)/m.exec(text);
        for (const match of (block?.[1] ?? "").matchAll(
            /^ {2}([A-Za-z0-9_-]+):\s*(?:#.*)?$/gm,
        ))
            found.push({ name: match[1] ?? "", where: path });
    }
    return found;
}

/** The members of one source in the files of root. */
export function discoverStatic(
    root: string,
    source: string,
    entries: readonly Entry[],
): Member[] {
    const colon = source.indexOf(":");
    const kind = colon === -1 ? source : source.slice(0, colon);
    const rest = colon === -1 ? "" : source.slice(colon + 1);
    if (kind === "glob") {
        const cut = rest.indexOf("#");
        const pattern = cut === -1 ? rest : rest.slice(0, cut);
        const derive = cut === -1 ? "" : rest.slice(cut + 1);
        const directories = pattern.endsWith("/");
        const found: Member[] = [];
        for (const { path, isDirectory } of entries) {
            if (
                isDirectory !== directories ||
                !fullMatch(path, pattern.replace(/\/$/, ""))
            )
                continue;
            const name = derive === "task" ? taskName(path) : baseName(path);
            if (name !== null && name !== "") found.push({ name, where: path });
        }
        return found;
    }
    if (kind === "grep") {
        const cut = rest.indexOf("#");
        const pattern = rest.slice(0, cut);
        const compiledRegex = new RegExp(rest.slice(cut + 1), "gm");
        const found: Member[] = [];
        for (const { path, isDirectory } of entries) {
            if (isDirectory || !fullMatch(path, pattern)) continue;
            const file = join(root, path);
            if (statSync(file).size > 2_000_000) continue;
            const text = readTextOrNull(file);
            if (text === null) continue;
            for (const match of text.matchAll(compiledRegex)) {
                const groups = match
                    .slice(1)
                    .filter((group): group is string => group !== undefined);
                found.push({
                    name: groups.length > 0 ? groups.join(" ") : match[0],
                    where: path,
                });
            }
        }
        return found;
    }
    if (source === "workflow:names" || source === "workflow:jobs")
        return workflowNames(root, entries, source.endsWith("jobs"));
    return [];
}

/** Runs a program and returns the non-empty lines of its output; a failure is a source that cannot be read. */
export function lines(program: string, args: readonly string[]): string[] {
    try {
        return capture(program, args)
            .split("\n")
            .filter((line) => line !== "");
    } catch (error) {
        throw new Unavailable(
            `${[program, ...args].slice(0, 3).join(" ")}: ${(error as Error).message.trim().slice(0, 120)}`,
        );
    }
}

function repositorySlug(root: string): string {
    const url =
        lines("git", ["-C", root, "remote", "get-url", "origin"])[0] ?? "";
    const match = /github\.com[:/]([^/]+\/[^/]+?)(?:\.git)?$/.exec(url);
    if (match?.[1] === undefined)
        throw new Unavailable("the origin is not a GitHub repository");
    return match[1];
}

/** The members of a source that only the platform or git history knows. */
export function discoverLive(
    root: string,
    source: string,
    organization: string,
): Member[] {
    let names: string[];
    if (source === "git:branches") {
        const refs = lines("git", [
            "-C",
            root,
            "for-each-ref",
            "--format=%(refname:short)",
            "refs/remotes/origin",
        ]);
        names = refs
            .map((ref) => ref.replace(/^origin\//, ""))
            .filter((name) => name !== "origin" && name !== "HEAD");
    } else if (source === "git:tags") {
        names = lines("git", [
            "-C",
            root,
            "for-each-ref",
            "--format=%(refname:short)",
            "refs/tags",
        ]);
    } else if (source === "git:subjects") {
        names = lines("git", ["-C", root, "log", "--format=%s"]);
    } else if (source === "gh:pr-titles") {
        names = lines("gh", [
            "pr",
            "list",
            "-R",
            repositorySlug(root),
            "--state",
            "all",
            "--limit",
            "1000",
            "--json",
            "title",
            "-q",
            ".[].title",
        ]);
    } else if (source === "gh:repos" || source === "gh:forks") {
        names = lines("gh", [
            "repo",
            "list",
            organization,
            source === "gh:repos" ? "--source" : "--fork",
            "--limit",
            "300",
            "--json",
            "name,isPrivate",
            "-q",
            ".[] | select(.isPrivate | not) | .name",
        ]);
    } else if (source === "gh:org-secrets" || source === "gh:org-variables") {
        const key = source.split("-").at(-1) ?? "";
        names = lines("gh", [
            "api",
            `orgs/${organization}/actions/${key}`,
            "--paginate",
            "-q",
            `.${key}[].name`,
        ]);
    } else if (source === "gh:package-tags") {
        names = [];
        const packages = lines("gh", [
            "api",
            `orgs/${organization}/packages?package_type=container`,
            "--paginate",
            "-q",
            ".[].name",
        ]);
        for (const name of packages) {
            names.push(
                ...lines("gh", [
                    "api",
                    `orgs/${organization}/packages/container/${name.replaceAll("/", "%2F")}/versions`,
                    "--paginate",
                    "-q",
                    ".[].metadata.container.tags[]",
                ]),
            );
        }
    } else throw new Unavailable(`unknown source ${source}`);
    return names.map((name) => ({ name, where: source }));
}

export interface Discovery {
    readonly found: Readonly<Record<string, readonly Member[]>>;
    readonly notes: readonly string[];
}

/** The members of every class: the files, and the platform when `live` is set; a source that cannot be read is a note. */
export function discoverMembers(
    root: string,
    classes: NamingClasses,
    live = false,
    organization = "cocreiamo",
    files: readonly string[] = repositoryFiles(root),
): Discovery {
    const entries = walk(files);
    const found: Record<string, Member[]> = {};
    const notes: string[] = [];
    const cache = new Map<string, readonly Member[] | null>();
    for (const [name, table] of Object.entries(classes)) {
        const members: Member[] = [];
        for (const source of sources(table.discover)) {
            if (!cache.has(source)) {
                try {
                    cache.set(
                        source,
                        isLive(source)
                            ? live
                                ? discoverLive(root, source, organization)
                                : null
                            : discoverStatic(root, source, entries),
                    );
                } catch (error) {
                    if (!(error instanceof Unavailable)) throw error;
                    cache.set(source, null);
                    notes.push(
                        `not discoverable, unverified: ${source}: ${error.message}`,
                    );
                }
            }
            members.push(...(cache.get(source) ?? []));
        }
        found[name] = members;
    }
    return { found, notes };
}

// ---- The check -------------------------------------------------------------------------

/** Whether the register lists the name, with its consumer, as one that a tool fixes (`NAME: consumer`). */
function isAccepted(table: NamingClass, member: string): boolean {
    return (table.accepted_names ?? []).some(
        (item) => item.split(":", 1)[0] === member,
    );
}

interface Reason {
    readonly name: string;
    readonly table: NamingClass;
    readonly long: boolean;
}

function faultSentence(reasons: readonly Reason[], member: string): string {
    const only = reasons[0];
    if (reasons.length === 1 && only !== undefined) {
        const { name, table, long } = only;
        const text = long
            ? `${String(member.length)} characters, over ${String(table.max_length)}`
            : `does not match ${table.grammar}`;
        return `${repr(member)} is a ${name} but ${text} (for example ${repr(table.example)}); ${DECLARE}`;
    }
    return `${repr(member)} belongs to no class of ${reasons.map((r) => r.name).join(", ")}; ${DECLARE}`;
}

/** Whether a name is ok or legacy, or the sentence that says what is wrong with it, and the class that holds it. */
export function judge(
    classes: NamingClasses,
    group: readonly string[],
    member: string,
): { kind: string; owner: string } {
    let legacy: string | undefined;
    const reasons: Reason[] = [];
    for (const name of group) {
        const table = classes[name];
        if (table === undefined) continue;
        const long = member.length > table.max_length;
        if (
            (regexp(table.pattern).test(member) && !long) ||
            isAccepted(table, member)
        )
            return { kind: "ok", owner: name };
        if (
            table.legacy_pattern !== undefined &&
            regexp(table.legacy_pattern).test(member)
        )
            legacy ??= name;
        reasons.push({ name, table, long });
    }
    if (legacy !== undefined) return { kind: "legacy", owner: legacy };
    return { kind: faultSentence(reasons, member), owner: group[0] ?? "" };
}

/**
 * The counts of each class and the faults. Classes that discover from the same sources share their
 * members: a member must belong to one of them.
 */
export function checkNames(
    classes: NamingClasses,
    found: Readonly<Record<string, readonly Member[]>>,
): { counts: Record<string, ClassCount>; faults: string[] } {
    const faults: string[] = [];
    const counts: Record<string, ClassCount> = {};
    const groups = new Map<string, string[]>();
    for (const [name, table] of Object.entries(classes)) {
        const key = JSON.stringify(sources(table.discover));
        groups.set(key, [...(groups.get(key) ?? []), name]);
        counts[name] = { members: 0, legacy: 0, faults: 0 };
    }
    for (const group of groups.values()) {
        const members = new Map<string, string>();
        for (const name of group)
            for (const member of found[name] ?? [])
                if (!members.has(member.name))
                    members.set(member.name, member.where);
        for (const [member, where] of members) {
            const { kind, owner } = judge(classes, group, member);
            const count = counts[owner];
            if (count === undefined) continue;
            count.members++;
            if (kind === "legacy") count.legacy++;
            else if (kind !== "ok") {
                count.faults++;
                faults.push(`${where}: ${kind}`);
            }
        }
    }
    return { counts, faults };
}

/** A class with a legacy form says its end and how many names remain. */
export function mergedLegacyFaults(merged: RawClasses): string[] {
    return Object.entries(merged).flatMap(([name, table]) =>
        "legacy_pattern" in table
            ? (["legacy_end", "legacy_max"] as const)
                  .filter((key) => !(key in table))
                  .map(
                      (key) =>
                          `naming.toml: [${name}] has a legacy_pattern without ${key}`,
                  )
            : [],
    );
}

/**
 * The legacy names of a class never exceed legacy_max, and where the files show every member the
 * maximum is the count: it only goes down, and a repository states it in its own naming.toml.
 */
export function ratchetFaults(
    merged: NamingClasses,
    counts: Readonly<Record<string, ClassCount>>,
    live: boolean,
): string[] {
    const faults: string[] = [];
    for (const [name, table] of Object.entries(merged)) {
        const limit = table.legacy_max;
        const found = counts[name]?.legacy ?? 0;
        if (limit === undefined) continue;
        if (found > limit)
            faults.push(
                `naming.toml: [${name}] has ${String(found)} legacy names, over legacy_max ${String(limit)}; rename the new ones`,
            );
        else if (found < limit && (table.check === "static" || live))
            faults.push(
                `naming.toml: [${name}] has ${String(found)} legacy names, under legacy_max ${String(limit)}; lower legacy_max to ${String(found)} (it only goes down)`,
            );
    }
    return faults;
}

/** A class of the repository with no member is not declared. */
export function emptyClassFaults(
    classes: NamingClasses,
    found: Readonly<Record<string, readonly Member[]>>,
    own: readonly string[],
    live: boolean,
): string[] {
    return own
        .filter(
            (name) =>
                (found[name] ?? []).length === 0 &&
                (live || classes[name]?.check === "static"),
        )
        .map(
            (name) =>
                `naming.toml: [${name}] has no member in this repository: it is not a class until something is found; remove it or fix its discovery`,
        );
}

function ownRegister(root: string, organizationPath: string): Register {
    const path = join(root, "naming.toml");
    if (
        existsSync(path) &&
        realpathSync(path) !== realpathSync(organizationPath)
    )
        return readRegister(path);
    return { classes: {}, pending: [] };
}

export interface NamingReport {
    readonly faults: readonly string[];
    readonly notes: readonly string[];
    readonly counts: Readonly<Record<string, ClassCount>>;
    readonly classes: NamingClasses;
}

/** The faults, notes, counts and classes of a repository. */
export function checkRepository(
    root: string,
    organizationPath: string,
    live = false,
    organization = "cocreiamo",
    files?: readonly string[],
): NamingReport {
    const { classes, pending } = readRegister(organizationPath);
    const faults = registerFaults(
        classes,
        pending,
        "organization",
        "naming.toml (organization)",
    );
    const own = ownRegister(root, organizationPath);
    faults.push(
        ...registerFaults(
            own.classes,
            own.pending,
            "repository",
            "naming.toml",
            Object.keys(classes),
        ),
    );
    const { merged, faults: mergeFaults } = mergeRegisters(
        classes,
        own.classes,
    );
    faults.push(...mergeFaults, ...mergedLegacyFaults(merged));
    if (faults.length > 0)
        return { faults, notes: [], counts: {}, classes: {} };
    const typed: Record<string, NamingClass> = {};
    for (const [name, table] of Object.entries(merged))
        typed[name] = asClass(name, table);
    const { found, notes } = discoverMembers(
        root,
        typed,
        live,
        organization,
        files,
    );
    const { counts, faults: nameFaults } = checkNames(typed, found);
    faults.push(
        ...nameFaults,
        ...ratchetFaults(typed, counts, live),
        ...emptyClassFaults(
            typed,
            found,
            Object.keys(own.classes).filter((name) => !(name in classes)),
            live,
        ),
    );
    const allNotes = [...notes];
    for (const entry of [...pending, ...own.pending])
        allNotes.push(
            `pending: ${String(entry.class)} (${String(entry.owner)}): ${String(entry.reason)}`,
        );
    for (const [name, table] of Object.entries(typed)) {
        const count = counts[name]?.legacy ?? 0;
        if (count > 0)
            allNotes.push(
                `legacy: ${String(count)} names of ${name} in the form of ${table.legacy_end ?? ""}`,
            );
        if (table.check === "live" && !live)
            allNotes.push(`not checked in the files: ${name} (needs --live)`);
    }
    return { faults, notes: allNotes, counts, classes: typed };
}
