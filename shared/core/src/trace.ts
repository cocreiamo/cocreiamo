// The backward trace of the requirements (requirements/requirements-model.md, rule 11).
//
// `--model` is the directory of the model, relative to the root (default `requirements`); the
// architecture repository passes `model`. `--adr-dir` is the directory of the ADRs of the
// repository, relative to the root (default `docs/adr`).
//
// Three checks, each a function of its inputs:
// - every requirement names a source: a clause of a standard (its number, never its text; an annex
//   clause is `A.2`), a stakeholder requirement, a decision of the founder or an ADR of the
//   repository itself (its four-digit number, which must name a file of `docs/adr/` when that
//   directory exists); the decision `unknown` is a warning, and a fault with --strict;
// - every verification names a requirement of the model;
// - every work record of type work-item names the requirements it satisfies, or says
//   `satisfies: none` with a `satisfies-reason`.
//
// A fourth check reads the attributes of a requirement (`@Characteristics`, rules 13 and 18):
// `rationale`, `type`, `priority`, `stability`, `status` and `risk` (the name of a file of
// `--risk-dir`, when that directory exists). What is written is always checked; with
// `--require-attributes` every requirement must also carry a rationale and a type.
import { existsSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

import {
    characteristics,
    exportModel,
    requirementDocs,
    requirementNames,
    sources,
    verifications,
} from "./sysml.ts";
import { parse, readRecords, type RecordText } from "./work.ts";

export const KINDS = ["clause", "stakeholder", "decision", "adr"] as const;
export const UNKNOWN = "unknown";
const DECISION_ID = /^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$/;
// A clause number: `5.2.5`, `5.2.5(b)`, the old `A2`, and an annex clause `A.2` or `A.2.1`.
const CLAUSE_NUMBER =
    /^(([A-Za-z]\.?)?\d+(\.\d+)*(\([a-z0-9]+\))?|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})$/;
const ADR_NUMBER = /^\d{4}$/;
const STAKEHOLDER_ID = /^[A-Za-z0-9]+([.-][A-Za-z0-9]+)*$/;
const FIELD_OF_KIND: Record<(typeof KINDS)[number], readonly string[]> = {
    clause: ["standard", "clause"],
    stakeholder: ["stakeholder"],
    decision: ["decision"],
    adr: ["adr"],
};
export const TYPES = [
    "functional",
    "quality",
    "constraint",
    "interface",
] as const;
export const PRIORITIES = ["essential", "important", "desirable"] as const;
export const STABILITIES = ["stable", "evolving", "volatile"] as const;
export const STATUSES = ["proposed", "approved", "baselined"] as const;
const RISK_ID = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const ALL_FIELDS = new Set([
    "kind",
    "standard",
    "clause",
    "stakeholder",
    "decision",
    "adr",
]);

/** The fields a marker sets, read as text or as the name of an enumeration value. */
export type Marker = Readonly<Record<string, string | null | undefined>>;
export type Markers = ReadonlyMap<string, readonly Marker[]>;

const tuple = (values: readonly string[]): string =>
    `(${values.map((v) => `'${v}'`).join(", ")})`;
const byText = (a: string, b: string): number => (a < b ? -1 : a > b ? 1 : 0);

/** The faults and the warnings of the sources. `adrs` is the set of the ADR numbers of the repository, or null when it keeps none to look in. */
export function sourceFaults(
    requirements: ReadonlySet<string>,
    found: Markers,
    adrs: ReadonlySet<string> | null = null,
): { faults: string[]; warnings: string[] } {
    const faults: string[] = [];
    const warnings: string[] = [];
    for (const requirement of [...requirements].toSorted(byText)) {
        const held = found.get(requirement) ?? [];
        if (held.length === 0)
            faults.push(
                `${requirement}: no source (kind clause, stakeholder or decision)`,
            );
        for (const source of held) {
            const kind = source["kind"];
            if (
                kind === undefined ||
                kind === null ||
                !(KINDS as readonly string[]).includes(kind)
            ) {
                faults.push(
                    `${requirement}: source kind ${kind === undefined ? "None" : `'${String(kind)}'`} is not one of ${tuple(KINDS)}`,
                );
                continue;
            }
            const needed = FIELD_OF_KIND[kind as (typeof KINDS)[number]];
            const extra = Object.entries(source)
                .filter(
                    ([k, v]) =>
                        v &&
                        ALL_FIELDS.has(k) &&
                        !needed.includes(k) &&
                        k !== "kind",
                )
                .map(([k]) => k)
                .toSorted();
            for (const f of extra)
                faults.push(`${requirement}: a ${kind} source sets ${f}`);
            for (const f of needed)
                if (!source[f])
                    faults.push(`${requirement}: a ${kind} source has no ${f}`);
            const clause = source["clause"];
            if (kind === "clause" && clause && !CLAUSE_NUMBER.test(clause))
                faults.push(
                    `${requirement}: clause '${clause}' is not a clause number (never the text of a clause)`,
                );
            const stakeholder = source["stakeholder"];
            if (
                kind === "stakeholder" &&
                stakeholder &&
                !STAKEHOLDER_ID.test(stakeholder)
            )
                faults.push(
                    `${requirement}: stakeholder '${stakeholder}' is not an id`,
                );
            const adr = source["adr"];
            if (kind === "adr" && adr && !ADR_NUMBER.test(adr))
                faults.push(
                    `${requirement}: adr '${adr}' is not an ADR number (four digits)`,
                );
            else if (kind === "adr" && adr && adrs !== null && !adrs.has(adr))
                faults.push(
                    `${requirement}: adr ${adr} is not an ADR of this repository`,
                );
            const decision = source["decision"];
            if (kind === "decision" && decision === UNKNOWN)
                warnings.push(
                    `${requirement}: source decision unknown, for the founder to resolve`,
                );
            else if (
                kind === "decision" &&
                decision &&
                !DECISION_ID.test(decision)
            )
                faults.push(
                    `${requirement}: decision '${decision}' is not a decision id (yyyy-mm-dd-slug)`,
                );
        }
    }
    for (const r of [...found.keys()]
        .filter((k) => !requirements.has(k))
        .toSorted(byText))
        faults.push(`${r}: a source on something that is not a requirement`);
    return { faults, warnings };
}

/** Faults of the attributes (`@Characteristics`). `risks` is the set of the risk records of the repository or null when it keeps none to look in; with `required`, a requirement that lacks a rationale or a type is a fault. */
export function attributeFaults(
    requirements: ReadonlySet<string>,
    found: Markers,
    risks: ReadonlySet<string> | null = null,
    required = false,
): string[] {
    const faults: string[] = [];
    for (const requirement of [...requirements].toSorted(byText)) {
        const held = found.get(requirement) ?? [];
        if (held.length > 1)
            faults.push(`${requirement}: more than one @Characteristics`);
        const fields: Marker = held[0] ?? {};
        if (required)
            for (const name of ["rationale", "type"])
                if (!fields[name])
                    faults.push(
                        `${requirement}: no ${name} (this repository requires the attributes)`,
                    );
        const rationale = fields["rationale"];
        if (
            rationale !== undefined &&
            rationale !== null &&
            rationale.split(/\s+/).filter(Boolean).length < 3
        )
            faults.push(
                `${requirement}: the rationale is shorter than three words`,
            );
        for (const [name, allowed] of [
            ["type", TYPES],
            ["priority", PRIORITIES],
            ["stability", STABILITIES],
            ["status", STATUSES],
        ] as const) {
            const value = fields[name];
            if (value && !(allowed as readonly string[]).includes(value))
                faults.push(
                    `${requirement}: ${name} '${value}' is not one of ${tuple(allowed)}`,
                );
        }
        const risk = fields["risk"];
        if (risk && !RISK_ID.test(risk))
            faults.push(
                `${requirement}: risk '${risk}' is not a risk record id`,
            );
        else if (risk && risks !== null && !risks.has(risk))
            faults.push(
                `${requirement}: risk ${risk} is not a record of this repository`,
            );
    }
    for (const r of [...found.keys()]
        .filter((k) => !requirements.has(k))
        .toSorted(byText))
        faults.push(`${r}: attributes on something that is not a requirement`);
    return faults;
}

const isDirectory = (path: string): boolean =>
    existsSync(path) && statSync(path).isDirectory();

/** The ids of the risk records in `riskDir` (files `<id>.md`, not README), or null when the directory does not exist. */
export function riskIds(root: string, riskDir: string): Set<string> | null {
    const folder = join(root, riskDir);
    if (!isDirectory(folder)) return null;
    return new Set(
        readdirSync(folder)
            .filter((n) => n.endsWith(".md") && n !== "README.md")
            .map((n) => n.slice(0, -3)),
    );
}

/** The numbers of the ADRs in `adrDir` (files `NNNN-slug.md`), or null when the directory does not exist: a repository with no ADRs cannot be asked about one. */
export function adrNumbers(root: string, adrDir: string): Set<string> | null {
    const folder = join(root, adrDir);
    if (!isDirectory(folder)) return null;
    return new Set(
        readdirSync(folder)
            .filter((n) => /^\d{4}-.*\.md$/.test(n))
            .map((n) => n.slice(0, 4)),
    );
}

/** Each verification verifies one requirement, of the model. */
export function verificationFaults(
    found: ReadonlyMap<string, ReadonlySet<string>>,
    names: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    for (const [verification, targets] of [...found].toSorted((a, b) =>
        byText(a[0], b[0]),
    )) {
        if (targets.size === 0)
            faults.push(`${verification}: verifies no requirement`);
        for (const t of [...targets].toSorted(byText))
            if (!names.has(t))
                faults.push(
                    `${verification}: verifies ${t}, which is not a requirement`,
                );
    }
    return faults;
}

/** Each verification that is a test names a test of the tree, or is listed as pending (tests/pending.toml). */
export function testFaults(
    verificationNames: Iterable<string>,
    titles: ReadonlySet<string>,
    pending: ReadonlySet<string>,
): string[] {
    return [...verificationNames]
        .filter(
            (name) =>
                name.startsWith("test_") &&
                !titles.has(name) &&
                !pending.has(name),
        )
        .toSorted(byText)
        .map((name) => `${name}: no test of the tree has this title`);
}

/** The work records: a work-item satisfies requirements of the model or says `satisfies: none` and why. */
export function workFaults(
    records: readonly RecordText[],
    names: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    for (const [stem, content] of records) {
        const parsed = parse(content);
        if (parsed === null || parsed.fields["type"] !== "work-item") continue;
        const { fields } = parsed;
        const satisfies = fields["satisfies"];
        if (
            satisfies === undefined ||
            satisfies === null ||
            satisfies === "" ||
            (Array.isArray(satisfies) && satisfies.length === 0)
        )
            faults.push(
                `${stem}.md: a work-item has no \`satisfies\` (requirements, or \`none\` with a reason)`,
            );
        else if (satisfies === "none") {
            if (!fields["satisfies-reason"])
                faults.push(
                    `${stem}.md: \`satisfies: none\` needs a \`satisfies-reason\``,
                );
        } else if (!Array.isArray(satisfies))
            faults.push(
                `${stem}.md: satisfies is a list of requirements or \`none\``,
            );
        else
            for (const r of satisfies)
                if (typeof r !== "string" || !names.has(r))
                    faults.push(
                        `${stem}.md: satisfies ${String(r)}, which is not a requirement`,
                    );
    }
    return faults;
}

export interface TraceOptions {
    readonly strict?: boolean;
    readonly modelDir?: string;
    readonly adrDir?: string;
    readonly required?: boolean;
    readonly riskDir?: string;
    /** The titles of the tests of the tree and the verifications still pending: each test verification must name one. */
    readonly tests?: {
        readonly titles: ReadonlySet<string>;
        readonly pending: ReadonlySet<string>;
    };
}

/** Checks the trace of the model in `modelDir` (relative to `root`). */
export function run(root: string, options: TraceOptions = {}): number {
    const model = exportModel(options.modelDir ?? "requirements", { root });
    const names = requirementNames(model);
    const ids = new Set(requirementDocs(model).keys());
    const sourced = sourceFaults(
        ids,
        sources(model),
        adrNumbers(root, options.adrDir ?? "docs/adr"),
    );
    let faults = sourced.faults;
    let warnings = sourced.warnings;
    faults.push(...verificationFaults(verifications(model), names));
    if (options.tests !== undefined)
        faults.push(
            ...testFaults(
                verifications(model).keys(),
                options.tests.titles,
                options.tests.pending,
            ),
        );
    faults.push(
        ...attributeFaults(
            ids,
            characteristics(model),
            riskIds(root, options.riskDir ?? "risks"),
            options.required ?? false,
        ),
    );
    if (isDirectory(join(root, "work")))
        faults.push(...workFaults(readRecords(root), names));
    if (options.strict) {
        faults = [...faults, ...warnings];
        warnings = [];
    }
    for (const line of warnings)
        console.log(`requirements:trace: warning: ${line}`);
    for (const line of faults) console.error(`requirements:trace: ${line}`);
    return faults.length > 0 ? 1 : 0;
}
