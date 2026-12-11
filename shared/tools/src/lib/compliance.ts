// Compliance computed from facts (shared/skills/keeping-compliance/SKILL.md). The model is the CUE
// package shared/compliance, exported to JSON by `mise run generate`; every status and every
// applicability here is a function of that model, the facts, the tree and the clock, which are
// parameters, so nothing is ever read as written by hand.
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { join, matchesGlob } from "node:path";
import { connect } from "node:tls";

import { FileError, parseJsonText } from "../../../core/src/index.ts";

export const MODEL_PATH = "shared/core/src/generated/compliance.json";
export const SNAPSHOT_PATH = "shared/readiness/compliance.json";
export const OSCAL_DIR = "shared/readiness/oscal";
/** How many days before an attestation, a provider review, an exception or a fact review ends the weekly report warns. */
export const WARN_DAYS = 30;
const DAY_MS = 86_400_000;
const MAX_READ_BYTES = 1_000_000;

// ---- The model, as the CUE package declares it ----------------------------------------

export type Condition =
    | { readonly component: string }
    | { readonly fact: string }
    | { readonly detected: string }
    | { readonly all: readonly Condition[] }
    | { readonly any: readonly Condition[] }
    | { readonly not: Condition };

export type EvidenceKind =
    | "test"
    | "scorecard"
    | "attestation"
    | "provider"
    | "by-hand"
    | "periodic"
    | "expiry"
    | "private";

export type Evidence =
    | { readonly kind: "test"; readonly requirement: string }
    | { readonly kind: "scorecard"; readonly check: string }
    | { readonly kind: "attestation"; readonly attestation: string }
    | { readonly kind: "provider"; readonly provider: string }
    | {
          readonly kind: "by-hand";
          readonly entry: string;
          readonly attestation: string;
      }
    | {
          readonly kind: "periodic";
          readonly workflow: string;
          readonly cadence_days: number;
      }
    | {
          readonly kind: "expiry";
          readonly source: "tls-certificate";
          readonly host: string;
          readonly min_days: number;
      }
    | { readonly kind: "private"; readonly record: string }
    | { readonly kind: "parts"; readonly parts: readonly Evidence[] }
    | { readonly kind: "client-sites"; readonly evidence: Evidence }
    | { readonly kind: "excepted"; readonly part_exception: string }
    | {
          readonly kind: "pending";
          readonly planned: EvidenceKind;
          readonly requirement: string;
          readonly todo: string;
      };

export type Observation =
    | { readonly repository: string }
    | {
          readonly facts:
              | "sites"
              | "clients"
              | "environment-secrets"
              | "in-house"
              | "organization";
      }
    | { readonly files: readonly string[] };

export interface Component {
    readonly title: string;
    readonly scope: string;
    readonly observed_by: Observation;
}
export interface Detector {
    readonly title: string;
    readonly files: readonly string[];
    readonly pattern?: string;
}
export type Fact =
    | {
          readonly state: "asked";
          readonly question: string;
          readonly contradicted_by: readonly string[];
      }
    | {
          readonly state: "answered";
          readonly question: string;
          readonly contradicted_by: readonly string[];
          readonly value: boolean;
          readonly decision: string;
          readonly review_by: string;
      };
export interface Parameter {
    readonly title: string;
    readonly strictest: "min" | "max";
    readonly by_framework: Readonly<Record<string, number>>;
    readonly value: number;
}
export interface Control {
    readonly title: string;
    readonly scf: readonly string[];
    readonly applies: Condition;
    readonly evidence: Evidence;
    readonly params: Readonly<Record<string, Parameter>>;
}
export interface Item {
    readonly title: string;
    readonly level: string;
    readonly control: string;
    readonly narrows?: Condition;
}
export interface Catalog {
    readonly name: string;
    readonly version: string;
    readonly read: string;
    readonly items: Readonly<Record<string, Item>>;
}
export interface Attestation {
    readonly role: string;
    readonly what: string;
    readonly date: string;
    readonly words: string;
    readonly valid_until: string;
}
export interface Provider {
    readonly name: string;
    readonly standard: string;
    readonly certificate_url: string;
    readonly theirs: string;
    readonly ours: string;
    readonly review_by: string;
}
export interface PrivateRecord {
    readonly where: string;
    readonly sha256: string;
    readonly signed_by: string;
    readonly date: string;
    readonly valid_until: string;
}
export interface Exception {
    readonly item: string;
    readonly decision: string;
    readonly owner_role: string;
    readonly reason: string;
    readonly compensating_control: string;
    readonly words: string;
    readonly expires: string;
}
/** An exception of one part of a control's evidence: the item is excepted only while every other part is met. */
export interface PartException {
    readonly control: string;
    readonly decision: string;
    readonly owner_role: string;
    readonly reason: string;
    readonly compensating_control: string;
    readonly words: string;
    readonly expires: string;
}
export interface Weakening {
    readonly item: string;
    readonly what: string;
    readonly decision: string;
}
export interface Model {
    readonly components: Readonly<Record<string, Component>>;
    readonly detectors: Readonly<Record<string, Detector>>;
    readonly facts: Readonly<Record<string, Fact>>;
    readonly controls: Readonly<Record<string, Control>>;
    readonly catalogs: Readonly<Record<string, Catalog>>;
    readonly attestations: Readonly<Record<string, Attestation>>;
    readonly providers: Readonly<Record<string, Provider>>;
    readonly private_records: Readonly<Record<string, PrivateRecord>>;
    readonly exceptions: Readonly<Record<string, Exception>>;
    readonly part_exceptions: Readonly<Record<string, PartException>>;
    readonly weakenings: Readonly<Record<string, Weakening>>;
}

const MODEL_KEYS = [
    "components",
    "detectors",
    "facts",
    "controls",
    "catalogs",
    "attestations",
    "providers",
    "private_records",
    "exceptions",
    "part_exceptions",
    "weakenings",
] as const;

/** The model from its JSON. CUE checked every field when it wrote the file, and `generate:check` fails on a file it did not write; here only its top level is checked. */
export function parseModel(file: string, value: unknown): Model {
    if (value === null || typeof value !== "object" || Array.isArray(value))
        throw new FileError(file, "", "is not an object");
    for (const key of MODEL_KEYS) {
        const part = (value as Record<string, unknown>)[key];
        if (part === null || typeof part !== "object" || Array.isArray(part))
            throw new FileError(file, key, "is not an object");
    }
    return value as Model;
}

export function readModel(root: string): Model {
    const file = join(root, MODEL_PATH);
    return parseModel(file, parseJsonText(file, readFileSync(file, "utf8")));
}

// ---- What the facts and the tree show ---------------------------------------------------

/** The typed facts of shared/facts the observations read. */
export interface OrganizationFacts {
    readonly repositories: Readonly<Record<string, unknown>>;
    readonly sites: Readonly<Record<string, unknown>>;
    readonly clients: Readonly<Record<string, unknown>>;
    readonly environments: Readonly<
        Record<string, { readonly secrets: readonly string[] }>
    >;
    readonly inHouse: Readonly<Record<string, unknown>>;
}

export interface Tree {
    /** Every tracked path, from the root, with `/`. */
    readonly files: readonly string[];
    /** The text of a tracked file. */
    readonly read: (path: string) => string;
}

export interface Observed {
    /** The instances of each component. */
    readonly components: Readonly<Record<string, number>>;
    /** The files each detector found. */
    readonly detections: Readonly<Record<string, readonly string[]>>;
}

const outside = (path: string): boolean =>
    path.startsWith("third_party/") || path.includes("/node_modules/");

function globbed(files: readonly string[], globs: readonly string[]): string[] {
    return files.filter(
        (f) => !outside(f) && globs.some((g) => matchesGlob(f, g)),
    );
}

function instances(
    observation: Observation,
    facts: OrganizationFacts,
    files: readonly string[],
): number {
    if ("repository" in observation)
        return observation.repository in facts.repositories ? 1 : 0;
    if ("files" in observation) return globbed(files, observation.files).length;
    switch (observation.facts) {
        case "organization":
            return 1;
        case "sites":
            return Object.keys(facts.sites).length;
        case "clients":
            return Object.keys(facts.clients).length;
        case "in-house":
            return Object.keys(facts.inHouse).length;
        case "environment-secrets":
            return Object.values(facts.environments).filter(
                (e) => e.secrets.length > 0,
            ).length;
    }
}

export function observe(
    model: Model,
    facts: OrganizationFacts,
    tree: Tree,
): Observed {
    const components: Record<string, number> = {};
    for (const [name, c] of Object.entries(model.components))
        components[name] = instances(c.observed_by, facts, tree.files);
    const detections: Record<string, string[]> = {};
    for (const [name, d] of Object.entries(model.detectors)) {
        const pattern =
            d.pattern === undefined ? null : new RegExp(d.pattern, "u");
        detections[name] = globbed(tree.files, d.files).filter((f) => {
            if (pattern === null) return true;
            const text = tree.read(f);
            return text.length <= MAX_READ_BYTES && pattern.test(text);
        });
    }
    return { components, detections };
}

// ---- Applicability --------------------------------------------------------------------

/** Three-valued: a fact still asked, or past its review, is unknown. */
export type Truth = "yes" | "no" | "unknown";

export function factTruth(fact: Fact | undefined, today: string): Truth {
    if (fact === undefined || fact.state === "asked") return "unknown";
    if (fact.review_by < today) return "unknown";
    return fact.value ? "yes" : "no";
}

export function evaluate(
    condition: Condition,
    model: Model,
    observed: Observed,
    today: string,
): Truth {
    if ("component" in condition)
        return (observed.components[condition.component] ?? 0) > 0
            ? "yes"
            : "no";
    if ("detected" in condition)
        return (observed.detections[condition.detected] ?? []).length > 0
            ? "yes"
            : "no";
    if ("fact" in condition)
        return factTruth(model.facts[condition.fact], today);
    if ("not" in condition) {
        const inner = evaluate(condition.not, model, observed, today);
        return inner === "unknown" ? inner : inner === "yes" ? "no" : "yes";
    }
    const parts = ("all" in condition ? condition.all : condition.any).map(
        (c) => evaluate(c, model, observed, today),
    );
    const decisive = "all" in condition ? "no" : "yes";
    if (parts.includes(decisive)) return decisive;
    if (parts.includes("unknown")) return "unknown";
    return decisive === "no" ? "yes" : "no";
}

/** applicable, not applicable, or assumed applicable because a fact is unknown: the conservative side. */
export type Applicability = "applicable" | "not-applicable" | "assumed";

const applicability = (truth: Truth): Applicability =>
    truth === "yes"
        ? "applicable"
        : truth === "no"
          ? "not-applicable"
          : "assumed";

// ---- Evidence -------------------------------------------------------------------------

/** What a run can read beyond the tree: absent, the evidence that needs it is unmet. */
export interface Readings {
    readonly today: string;
    /** Every test title of the tree. */
    readonly titles: ReadonlySet<string>;
    /** Every requirement name of the models. */
    readonly requirements: ReadonlySet<string>;
    /** The verifications the models state for each requirement. */
    readonly verifications: Readonly<Record<string, readonly string[]>>;
    /** The `what` of every entry of infrastructure/configured-by-hand.yaml. */
    readonly byHand: ReadonlySet<string>;
    /** The day of the last successful run of each workflow, by name; null when not read. */
    readonly runs: Readonly<Record<string, string>> | null;
    /** The days left of each host's certificate; null when not read. */
    readonly certificates: Readonly<Record<string, number>> | null;
    /** The Scorecard score of each check; null when not read. */
    readonly scorecard: Readonly<Record<string, number>> | null;
}

export interface Verdict {
    readonly met: boolean;
    readonly why: string;
}

const snakeOf = (name: string): string =>
    name
        .replace(/([a-z0-9])([A-Z])/g, "$1_$2")
        .replace(/([A-Z])([A-Z][a-z])/g, "$1_$2")
        .toLowerCase();

export function daysBetween(from: string, to: string): number {
    return Math.round((Date.parse(to) - Date.parse(from)) / DAY_MS);
}

const fresh = (today: string, until: string): boolean => today <= until;

export function judge(
    evidence: Evidence,
    model: Model,
    readings: Readings,
): Verdict {
    const { today } = readings;
    switch (evidence.kind) {
        case "test": {
            if (!readings.requirements.has(evidence.requirement))
                return {
                    met: false,
                    why: `no requirement ${evidence.requirement}`,
                };
            const named = [
                `test_${snakeOf(evidence.requirement)}`,
                ...(readings.verifications[evidence.requirement] ?? []),
            ].filter((v) => readings.titles.has(v));
            if (named.length === 0)
                return {
                    met: false,
                    why: `no test verifies ${evidence.requirement}`,
                };
            const proven = named.find((v) =>
                readings.titles.has(`${v}_detects_violation`),
            );
            return proven === undefined
                ? {
                      met: false,
                      why: `no test of ${evidence.requirement} has a failing companion, so none can fail`,
                  }
                : {
                      met: true,
                      why: `${proven} and its companion pass on main`,
                  };
        }
        case "scorecard": {
            if (readings.scorecard === null)
                return { met: false, why: "the Scorecard was not read" };
            const score = readings.scorecard[evidence.check];
            return score === 10 || score === -1
                ? {
                      met: true,
                      why: `Scorecard ${evidence.check} at ${String(score)}`,
                  }
                : { met: false, why: `Scorecard ${evidence.check} below 10` };
        }
        case "attestation": {
            const a = model.attestations[evidence.attestation];
            if (a === undefined)
                return {
                    met: false,
                    why: `no attestation ${evidence.attestation}`,
                };
            return fresh(today, a.valid_until)
                ? {
                      met: true,
                      why: `attested on ${a.date}, valid until ${a.valid_until}`,
                  }
                : {
                      met: false,
                      why: `attestation expired on ${a.valid_until}`,
                  };
        }
        case "provider": {
            const p = model.providers[evidence.provider];
            if (p === undefined)
                return { met: false, why: `no provider ${evidence.provider}` };
            return fresh(today, p.review_by)
                ? {
                      met: true,
                      why: `${p.standard} of ${p.name}, reviewed until ${p.review_by}`,
                  }
                : {
                      met: false,
                      why: `the review of ${p.name} was due on ${p.review_by}`,
                  };
        }
        case "by-hand": {
            if (!readings.byHand.has(evidence.entry))
                return {
                    met: false,
                    why: `no entry "${evidence.entry}" configured by hand`,
                };
            return judge(
                { kind: "attestation", attestation: evidence.attestation },
                model,
                readings,
            );
        }
        case "periodic": {
            if (readings.runs === null)
                return { met: false, why: "the runs were not read" };
            const last = readings.runs[evidence.workflow];
            if (last === undefined)
                return {
                    met: false,
                    why: `no successful run of ${evidence.workflow}`,
                };
            return daysBetween(last, today) <= evidence.cadence_days
                ? {
                      met: true,
                      why: `${evidence.workflow} succeeded on ${last}`,
                  }
                : {
                      met: false,
                      why: `${evidence.workflow} last succeeded on ${last}, older than ${String(evidence.cadence_days)} days`,
                  };
        }
        case "expiry": {
            const left = readings.certificates?.[evidence.host];
            if (left === undefined)
                return {
                    met: false,
                    why: `the certificate of ${evidence.host} was not read`,
                };
            return left >= evidence.min_days
                ? { met: true, why: `${String(left)} days left` }
                : {
                      met: false,
                      why: `${String(left)} days left, below ${String(evidence.min_days)}`,
                  };
        }
        case "private": {
            const r = model.private_records[evidence.record];
            if (r === undefined)
                return {
                    met: false,
                    why: `no private record ${evidence.record}`,
                };
            return fresh(today, r.valid_until)
                ? {
                      met: true,
                      why: `signed record sha256:${r.sha256.slice(0, 12)} valid until ${r.valid_until}`,
                  }
                : {
                      met: false,
                      why: `private record expired on ${r.valid_until}`,
                  };
        }
        case "parts": {
            const verdicts = evidence.parts.map((p) =>
                judge(p, model, readings),
            );
            const unmet = verdicts.filter((v) => !v.met);
            return unmet.length === 0
                ? { met: true, why: "every part is met" }
                : {
                      met: false,
                      why: `${String(unmet.length)} of ${String(verdicts.length)} parts unmet: ${unmet.map((v) => v.why).join("; ")}`,
                  };
        }
        case "client-sites":
            return judge(evidence.evidence, model, readings);
        case "excepted": {
            const e = model.part_exceptions[evidence.part_exception];
            if (e === undefined)
                return {
                    met: false,
                    why: `no part exception ${evidence.part_exception}`,
                };
            return {
                met: false,
                why: fresh(today, e.expires)
                    ? `excepted until ${e.expires}: ${e.reason}`
                    : `the exception ${evidence.part_exception} ended on ${e.expires}`,
            };
        }
        case "pending":
            return {
                met: false,
                why: `no evidence yet (${evidence.planned} for ${evidence.requirement})`,
            };
    }
}

/** True when the evidence is unmet only by parts excepted by a fresh exception: the item is then excepted, never met. */
export function exceptedByParts(
    evidence: Evidence,
    model: Model,
    readings: Readings,
): boolean {
    const unmet = (
        evidence.kind === "parts" ? evidence.parts : [evidence]
    ).filter((p) => !judge(p, model, readings).met);
    return (
        unmet.length > 0 &&
        unmet.every((p) => {
            if (p.kind === "parts") return exceptedByParts(p, model, readings);
            if (p.kind !== "excepted") return false;
            const e = model.part_exceptions[p.part_exception];
            return e !== undefined && fresh(readings.today, e.expires);
        })
    );
}

// ---- Scope: the client sites are a world apart ----------------------------------------

/** Who a count is for: the organization's never holds a client-site part, which each client project's own statement of applicability holds (decision 2026-12-10-client-sites-never-count-against-the-organization). */
export type ReportScope = "organization" | "client-sites";

const ofClientSites = (model: Model, component: string): boolean =>
    model.components[component]?.scope === "client-sites";

/** What a scope sees: the organization no client-site component, a client project only those. */
export function observedFor(
    model: Model,
    observed: Observed,
    scope: ReportScope,
): Observed {
    const components: Record<string, number> = {};
    for (const [name, count] of Object.entries(observed.components))
        components[name] =
            (scope === "client-sites") === ofClientSites(model, name)
                ? count
                : 0;
    return { ...observed, components };
}

const isClientPart = (e: Evidence): boolean => e.kind === "client-sites";

function joined(parts: readonly Evidence[]): Evidence | null {
    const [first, ...rest] = parts;
    if (first === undefined) return null;
    return rest.length === 0 ? first : { kind: "parts", parts };
}

/** The evidence a scope judges: the organization's without the client-sites parts; a client project's only those, or the whole evidence of a control only client sites have. Null: the scope holds no part. */
export function evidenceFor(
    evidence: Evidence,
    scope: ReportScope,
): Evidence | null {
    const parts = evidence.kind === "parts" ? evidence.parts : [evidence];
    if (!parts.some(isClientPart)) return evidence;
    return scope === "organization"
        ? joined(parts.filter((p) => !isClientPart(p)))
        : joined(
              parts.flatMap((p) =>
                  p.kind === "client-sites" ? [p.evidence] : [],
              ),
          );
}

/** A control whose condition names a client-site component beside one of the organization is split: its client-site part is marked, so the organization's count leaves it out. */
export function scopeFaults(model: Model): string[] {
    const found: string[] = [];
    for (const [id, control] of Object.entries(model.controls)) {
        const named = componentsOf(control.applies);
        const client = named.some((c) => ofClientSites(model, c));
        const own = named.some((c) => !ofClientSites(model, c));
        const parts =
            control.evidence.kind === "parts"
                ? control.evidence.parts
                : [control.evidence];
        const marked = parts.some(isClientPart);
        if (client && own && !marked)
            found.push(
                `control ${id} applies to the client sites and to the organization but marks no client-sites part, so the organization's count would hold the client-site part`,
            );
        if (marked && !(client && own))
            found.push(
                `control ${id} marks a client-sites part but does not apply to both the client sites and the organization`,
            );
    }
    return found;
}

// ---- The assessment --------------------------------------------------------------------

export type Status = "met" | "unmet" | "excepted" | "not-applicable";

export interface Assessed {
    readonly framework: string;
    readonly id: string;
    readonly title: string;
    readonly control: string;
    readonly applicability: Applicability;
    readonly status: Status;
    readonly why: string;
    readonly todo: string;
}

function todoOf(evidence: Evidence): string {
    if (evidence.kind === "pending") return evidence.todo;
    if (evidence.kind === "parts")
        return evidence.parts
            .map(todoOf)
            .filter((t) => t !== "")
            .join(" ");
    if (evidence.kind === "client-sites") return todoOf(evidence.evidence);
    return "";
}

export function itemCondition(item: Item, control: Control): Condition {
    return item.narrows === undefined
        ? control.applies
        : { all: [control.applies, item.narrows] };
}

const NO_PART: Verdict = {
    met: false,
    why: "this scope holds no part of the evidence",
};

/** Every item as `scope` sees it: by default the organization, which never counts a client-site part. */
export function assess(
    model: Model,
    seen: Observed,
    readings: Readings,
    scope: ReportScope = "organization",
): Assessed[] {
    const observed = observedFor(model, seen, scope);
    const exceptions = new Map(
        Object.values(model.exceptions)
            .filter((e) => fresh(readings.today, e.expires))
            .map((e) => [e.item, e]),
    );
    const out: Assessed[] = [];
    for (const [framework, catalog] of Object.entries(model.catalogs))
        for (const [id, item] of Object.entries(catalog.items)) {
            const control = model.controls[item.control];
            if (control === undefined)
                throw new Error(
                    `${framework} ${id}: no control ${item.control}`,
                );
            const condition = itemCondition(item, control);
            const theirs =
                scope === "organization" ||
                componentsOf(condition).some((c) => ofClientSites(model, c));
            const applies = theirs
                ? applicability(
                      evaluate(condition, model, observed, readings.today),
                  )
                : "not-applicable";
            const evidence = evidenceFor(control.evidence, scope);
            const verdict =
                evidence === null ? NO_PART : judge(evidence, model, readings);
            const exception = exceptions.get(id);
            const byParts =
                evidence !== null && exceptedByParts(evidence, model, readings);
            const status: Status =
                applies === "not-applicable"
                    ? "not-applicable"
                    : verdict.met
                      ? "met"
                      : exception === undefined && !byParts
                        ? "unmet"
                        : "excepted";
            out.push({
                framework,
                id,
                title: item.title,
                control: item.control,
                applicability: applies,
                status,
                why:
                    status === "excepted" && exception !== undefined
                        ? `excepted until ${exception.expires}: ${exception.reason}`
                        : verdict.why,
                todo: evidence === null ? "" : todoOf(evidence),
            });
        }
    return out;
}

export interface FrameworkCount {
    readonly total: number;
    readonly met: number;
    readonly unmet: number;
    readonly excepted: number;
    readonly "not-applicable": number;
    readonly assumed: number;
}

export function countsOf(
    assessed: readonly Assessed[],
): Record<string, FrameworkCount> {
    const out: Record<string, FrameworkCount> = {};
    for (const a of assessed) {
        const c = out[a.framework] ?? {
            total: 0,
            met: 0,
            unmet: 0,
            excepted: 0,
            "not-applicable": 0,
            assumed: 0,
        };
        out[a.framework] = {
            ...c,
            total: c.total + 1,
            [a.status]: c[a.status] + 1,
            assumed: c.assumed + (a.applicability === "assumed" ? 1 : 0),
        };
    }
    return Object.fromEntries(
        Object.entries(out).toSorted(([a], [b]) => a.localeCompare(b)),
    );
}

// ---- The contract ----------------------------------------------------------------------

/** What is wrong with the model against the tree: each kind of evidence has the shape its kind needs, every link resolves, no negative fact is contradicted. */
export function faults(
    model: Model,
    observed: Observed,
    readings: Readings,
    exists: (path: string) => boolean,
    decisionText: (path: string) => string,
): string[] {
    const found: string[] = [];
    const items = new Map<string, string>();
    for (const [framework, catalog] of Object.entries(model.catalogs))
        for (const id of Object.keys(catalog.items)) {
            const other = items.get(id);
            if (other !== undefined)
                found.push(`item ${id} is in both ${other} and ${framework}`);
            items.set(id, framework);
        }
    const links = (e: Evidence, at: string): void => {
        if (e.kind === "test" && !readings.requirements.has(e.requirement))
            found.push(
                `${at}: the requirement ${e.requirement} does not exist`,
            );
        if (e.kind === "by-hand" && !readings.byHand.has(e.entry))
            found.push(
                `${at}: no entry "${e.entry}" in infrastructure/configured-by-hand.yaml`,
            );
        if (e.kind === "periodic" && !exists(`.github/workflows/${e.workflow}`))
            found.push(`${at}: no workflow .github/workflows/${e.workflow}`);
        if (e.kind === "parts") for (const p of e.parts) links(p, at);
        if (e.kind === "client-sites") links(e.evidence, at);
    };
    for (const [id, control] of Object.entries(model.controls))
        links(control.evidence, `control ${id}`);
    found.push(...scopeFaults(model));
    for (const [name, fact] of Object.entries(model.facts)) {
        if (fact.state === "answered" && !exists(fact.decision))
            found.push(`fact ${name}: no decision ${fact.decision}`);
        if (factTruth(fact, readings.today) !== "no") continue;
        for (const detector of fact.contradicted_by) {
            const hits = observed.detections[detector] ?? [];
            if (hits.length > 0)
                found.push(
                    `fact ${name} is declared false, but ${detector} finds ${hits.slice(0, 3).join(", ")}`,
                );
        }
    }
    for (const [name, e] of Object.entries(model.exceptions)) {
        if (!items.has(e.item))
            found.push(`exception ${name}: no item ${e.item}`);
        if (!exists(e.decision))
            found.push(`exception ${name}: no decision ${e.decision}`);
        else if (!decisionText(e.decision).includes(e.words.slice(1, -1)))
            found.push(
                `exception ${name}: the decision does not hold the words quoted`,
            );
    }
    for (const [name, e] of Object.entries(model.part_exceptions)) {
        if (!exists(e.decision))
            found.push(`part exception ${name}: no decision ${e.decision}`);
        else if (!decisionText(e.decision).includes(e.words.slice(1, -1)))
            found.push(
                `part exception ${name}: the decision does not hold the words quoted`,
            );
    }
    for (const [name, w] of Object.entries(model.weakenings)) {
        if (!exists(w.decision))
            found.push(`weakening ${name}: no decision ${w.decision}`);
        else if (!decisionText(w.decision).includes(w.item))
            found.push(
                `weakening ${name}: the decision does not name ${w.item}`,
            );
    }
    return found;
}

// ---- The snapshot and what changed -----------------------------------------------------

/** The structure of each item that a pull request may change: never a status, which depends on the day. */
export interface SnapshotItem {
    readonly control: string;
    readonly applicability: Applicability;
    readonly condition: string;
    readonly evidence: readonly string[];
}
export interface ScopeSnapshot {
    readonly catalogs: Readonly<
        Record<
            string,
            {
                readonly version: string;
                readonly items: Readonly<Record<string, SnapshotItem>>;
            }
        >
    >;
}
/** The organization's items at the top, the client projects' apart: an item that moves there has not stopped applying. */
export interface Snapshot extends ScopeSnapshot {
    readonly client_sites: ScopeSnapshot;
}

/** The leaves of an evidence, as `kind:reference`; a pending leaf is `pending:<planned>`. */
export function leaves(evidence: Evidence): string[] {
    switch (evidence.kind) {
        case "parts":
            return evidence.parts.flatMap(leaves).toSorted();
        case "client-sites":
            return leaves(evidence.evidence).map((l) => `client-sites/${l}`);
        case "pending":
            return [`pending:${evidence.planned}`];
        case "excepted":
            return [`excepted:${evidence.part_exception}`];
        case "test":
            return [`test:${evidence.requirement}`];
        case "scorecard":
            return [`scorecard:${evidence.check}`];
        case "attestation":
            return [`attestation:${evidence.attestation}`];
        case "provider":
            return [`provider:${evidence.provider}`];
        case "by-hand":
            return [`by-hand:${evidence.attestation}`];
        case "periodic":
            return [`periodic:${evidence.workflow}`];
        case "expiry":
            return [`expiry:${evidence.host}`];
        case "private":
            return [`private:${evidence.record}`];
    }
}

export function snapshot(
    model: Model,
    assessed: readonly Assessed[],
    clientSites: readonly Assessed[] = [],
): Snapshot {
    return {
        ...scopeSnapshot(model, assessed, "organization"),
        client_sites: scopeSnapshot(model, clientSites, "client-sites"),
    };
}

function scopeSnapshot(
    model: Model,
    assessed: readonly Assessed[],
    scope: ReportScope,
): ScopeSnapshot {
    const byKey = new Map(assessed.map((a) => [`${a.framework} ${a.id}`, a]));
    const catalogs: Record<
        string,
        { version: string; items: Record<string, SnapshotItem> }
    > = {};
    for (const [framework, catalog] of Object.entries(model.catalogs)) {
        const items: Record<string, SnapshotItem> = {};
        for (const [id, item] of Object.entries(catalog.items)) {
            const control = model.controls[item.control];
            const a = byKey.get(`${framework} ${id}`);
            if (control === undefined || a === undefined) continue;
            if (
                scope === "client-sites" &&
                a.applicability === "not-applicable"
            )
                continue;
            const evidence = evidenceFor(control.evidence, scope);
            items[id] = {
                control: item.control,
                applicability: a.applicability,
                condition: JSON.stringify(itemCondition(item, control)),
                evidence: evidence === null ? [] : leaves(evidence),
            };
        }
        if (scope === "organization" || Object.keys(items).length > 0)
            catalogs[framework] = { version: catalog.version, items };
    }
    return { catalogs };
}

export interface Change {
    readonly framework: string;
    readonly id: string;
    readonly what: string;
}

/** Items that apply now and did not apply in `base` (or are new), and are not met: the pull request that made them apply is held until they are met or excepted. */
export function newlyApplicable(
    base: ScopeSnapshot,
    current: ScopeSnapshot,
    assessed: readonly Assessed[],
): Change[] {
    const status = new Map(assessed.map((a) => [`${a.framework} ${a.id}`, a]));
    const out: Change[] = [];
    for (const [framework, catalog] of Object.entries(current.catalogs))
        for (const [id, item] of Object.entries(catalog.items)) {
            const before = base.catalogs[framework]?.items[id];
            const a = status.get(`${framework} ${id}`);
            if (item.applicability === "not-applicable" || a === undefined)
                continue;
            if (
                before !== undefined &&
                before.applicability !== "not-applicable"
            )
                continue;
            if (a.status === "met" || a.status === "excepted") continue;
            out.push({
                framework,
                id,
                what: `${before === undefined ? "new item" : "this now applies"}: ${a.title}. Do: ${a.todo === "" ? a.why : a.todo}`,
            });
        }
    return out;
}

/** Changes that weaken an item (edge M): it stops applying, loses a real evidence, or leaves its catalog; each needs a weakening record of the founder. */
export function weakenings(
    base: ScopeSnapshot,
    current: Snapshot,
    model: Model,
): Change[] {
    const moved = (framework: string, id: string): boolean =>
        (current.client_sites.catalogs[framework]?.items[id]?.applicability ??
            "not-applicable") !== "not-applicable";
    const approved = new Set(
        Object.values(model.weakenings).map((w) => w.item),
    );
    const out: Change[] = [];
    for (const [framework, catalog] of Object.entries(base.catalogs))
        for (const [id, before] of Object.entries(catalog.items)) {
            if (approved.has(id)) continue;
            const after = current.catalogs[framework]?.items[id];
            if (after === undefined) {
                out.push({ framework, id, what: "the item left its catalog" });
                continue;
            }
            if (
                before.applicability !== "not-applicable" &&
                after.applicability === "not-applicable" &&
                !moved(framework, id)
            )
                out.push({ framework, id, what: "the item stops applying" });
            const kept = new Set(after.evidence);
            const lost = before.evidence.filter(
                (e) => !e.startsWith("pending:") && !kept.has(e),
            );
            if (lost.length > 0)
                out.push({
                    framework,
                    id,
                    what: `the evidence ${lost.join(", ")} was removed`,
                });
        }
    return out;
}

/** What is about to lapse within `WARN_DAYS`: an attestation, a provider review, a private record, an exception or the review of a fact. */
export function lapsing(model: Model, today: string): string[] {
    const soon = (until: string): boolean =>
        until >= today && daysBetween(today, until) <= WARN_DAYS;
    const out: string[] = [];
    for (const [n, a] of Object.entries(model.attestations))
        if (soon(a.valid_until))
            out.push(`attestation ${n} ends on ${a.valid_until}: ${a.what}`);
    for (const [n, p] of Object.entries(model.providers))
        if (soon(p.review_by))
            out.push(`provider ${n} is to review by ${p.review_by}`);
    for (const [n, r] of Object.entries(model.private_records))
        if (soon(r.valid_until))
            out.push(`private record ${n} ends on ${r.valid_until}`);
    for (const [n, e] of Object.entries(model.exceptions))
        if (soon(e.expires))
            out.push(`exception ${n} (${e.item}) ends on ${e.expires}`);
    for (const [n, e] of Object.entries(model.part_exceptions))
        if (soon(e.expires))
            out.push(`part exception ${n} (${e.control}) ends on ${e.expires}`);
    for (const [n, f] of Object.entries(model.facts))
        if (f.state === "answered" && soon(f.review_by))
            out.push(`fact ${n} is to review by ${f.review_by}`);
    return out;
}

/** The facts still asked: each is a question for the founder, and every item that reads one is assumed applicable. */
export function questions(model: Model): string[] {
    return Object.entries(model.facts)
        .filter(([, f]) => f.state === "asked")
        .map(([n, f]) => `${n}: ${f.question}`);
}

// ---- OSCAL and the statement of applicability (edge P) --------------------------------

const OSCAL_VERSION = "1.2.3";
const NS = "https://cocreiamo.dev/ns/oscal";

/** A UUID of version 5 shape from a name, so the generated files change only when the model does. */
export function uuidOf(name: string): string {
    const h = createHash("sha1").update(`cocreiamo:${name}`).digest("hex");
    const variant = ((Number.parseInt(h.slice(16, 18), 16) & 0x3f) | 0x80)
        .toString(16)
        .padStart(2, "0");
    return `${h.slice(0, 8)}-${h.slice(8, 12)}-5${h.slice(13, 16)}-${variant}${h.slice(18, 20)}-${h.slice(20, 32)}`;
}

/** A token OSCAL accepts as an id. */
const token = (id: string): string => (/^[A-Za-z_]/.test(id) ? id : `c-${id}`);

function componentsOf(condition: Condition): string[] {
    if ("component" in condition) return [condition.component];
    if ("not" in condition) return [];
    if ("all" in condition) return condition.all.flatMap(componentsOf);
    if ("any" in condition) return condition.any.flatMap(componentsOf);
    return [];
}

export function componentDefinition(model: Model, today: string): unknown {
    const byComponent = new Map<string, string[]>();
    for (const [id, control] of Object.entries(model.controls))
        for (const c of new Set(componentsOf(control.applies)))
            byComponent.set(c, [...(byComponent.get(c) ?? []), id]);
    return {
        "component-definition": {
            uuid: uuidOf("component-definition"),
            metadata: {
                title: "The components of the organization and the controls they bring",
                "last-modified": `${today}T00:00:00Z`,
                version: today,
                "oscal-version": OSCAL_VERSION,
            },
            components: Object.entries(model.components)
                .map(([name, c]) => ({
                    uuid: uuidOf(`component ${name}`),
                    type: "service",
                    title: name,
                    description: c.title,
                    props: [{ name: "scope", ns: NS, value: c.scope }],
                    "control-implementations": [
                        {
                            uuid: uuidOf(`implementation ${name}`),
                            source: "#the-organization-control-set",
                            description: `The controls whose condition names ${name}.`,
                            "implemented-requirements": (
                                byComponent.get(name) ?? []
                            ).map((id) => {
                                const control = model.controls[id];
                                return {
                                    uuid: uuidOf(`requirement ${name} ${id}`),
                                    "control-id": token(id),
                                    description: control?.title ?? id,
                                    props: [
                                        {
                                            name: "applies-when",
                                            ns: NS,
                                            value: JSON.stringify(
                                                control?.applies,
                                            ),
                                        },
                                        {
                                            name: "evidence",
                                            ns: NS,
                                            value:
                                                control === undefined
                                                    ? "none"
                                                    : leaves(
                                                          control.evidence,
                                                      ).join(" "),
                                        },
                                    ],
                                    ...(control === undefined ||
                                    Object.keys(control.params).length === 0
                                        ? {}
                                        : {
                                              "set-parameters": Object.entries(
                                                  control.params,
                                              ).map(([p, v]) => ({
                                                  "param-id": token(p),
                                                  values: [String(v.value)],
                                              })),
                                          }),
                                };
                            }),
                        },
                    ],
                }))
                .filter(
                    (c) =>
                        c["control-implementations"][0]?.[
                            "implemented-requirements"
                        ].length !== 0,
                ),
        },
    };
}

const STATE: Readonly<Record<Status, string>> = {
    met: "satisfied",
    unmet: "not-satisfied",
    excepted: "not-satisfied",
    "not-applicable": "satisfied",
};

export function assessmentResults(
    assessed: readonly Assessed[],
    today: string,
): unknown {
    return {
        "assessment-results": {
            uuid: uuidOf(`assessment-results ${today}`),
            metadata: {
                title: "The readiness of the organization, computed from its facts",
                "last-modified": `${today}T00:00:00Z`,
                version: today,
                "oscal-version": OSCAL_VERSION,
            },
            "import-ap": { href: "#computed-by-mise-run-compliance" },
            results: [
                {
                    uuid: uuidOf(`result ${today}`),
                    title: `Assessment of ${today}`,
                    description:
                        "Every item of every catalog: its computed applicability and status.",
                    start: `${today}T00:00:00Z`,
                    "reviewed-controls": {
                        "control-selections": [{ "include-all": {} }],
                    },
                    findings: assessed.map((a) => ({
                        uuid: uuidOf(`finding ${a.framework} ${a.id}`),
                        title: `${a.framework} ${a.id}`,
                        description: a.title,
                        props: [
                            { name: "status", ns: NS, value: a.status },
                            {
                                name: "control",
                                ns: NS,
                                value: token(a.control),
                            },
                        ],
                        target: {
                            type: "objective-id",
                            "target-id": token(
                                `${a.framework}_${a.id}`.replace(
                                    /[^A-Za-z0-9._-]/g,
                                    "-",
                                ),
                            ),
                            status: {
                                state: STATE[a.status],
                                ...(a.status === "not-applicable"
                                    ? { reason: "not-applicable" }
                                    : {}),
                            },
                            ...(a.why === "" ? {} : { remarks: a.why }),
                        },
                    })),
                },
            ],
        },
    };
}

export function statementOfApplicability(
    model: Model,
    assessed: readonly Assessed[],
    today: string,
    scope: ReportScope = "organization",
): string {
    const counts = countsOf(assessed);
    const whose =
        scope === "organization"
            ? "the organization, which never counts a client-site part"
            : "the client sites, each a world apart from the organization, whose own project holds it";
    const lines = [
        "<!-- Generated by mise run compliance:generate; never edit by hand. -->",
        "",
        `# Statement of applicability of ${scope === "organization" ? "the organization" : "the client sites"}, ${today}`,
        "",
        `Every item of every adopted catalog, with its applicability and its status for ${whose}, computed from the facts (shared/skills/keeping-compliance/SKILL.md). An item assumed applicable reads a fact the founder has not yet answered.`,
        "",
        "| Catalog | Version | Items | Met | Unmet | Excepted | Not applicable | Assumed applicable |",
        "| --- | --- | --- | --- | --- | --- | --- | --- |",
        ...Object.entries(counts).map(
            ([f, c]) =>
                `| ${f} | ${model.catalogs[f]?.version ?? ""} | ${String(c.total)} | ${String(c.met)} | ${String(c.unmet)} | ${String(c.excepted)} | ${String(c["not-applicable"])} | ${String(c.assumed)} |`,
        ),
        "",
    ];
    for (const [framework, catalog] of Object.entries(model.catalogs)) {
        if (!(framework in counts)) continue;
        lines.push(`## ${catalog.name} (${catalog.version})`, "");
        lines.push("| Item | Title | Control | Applicability | Status |");
        lines.push("| --- | --- | --- | --- | --- |");
        for (const a of assessed.filter((x) => x.framework === framework))
            lines.push(
                `| ${a.id} | ${a.title.replace(/\|/g, "\\|")} | ${a.control} | ${a.applicability} | ${a.status} |`,
            );
        lines.push("");
    }
    return lines.join("\n");
}

export const COMPONENTS_PAGE_PATH = "architecture/compliance/components.md";

/** The three levels a reader from outside sees; a scope the schema adds and this map lacks fails here. */
const LEVEL_OF_SCOPE: Readonly<
    Record<string, "organization" | "platform" | "project">
> = {
    organization: "organization",
    "public-monorepo": "platform",
    "private-monorepo": "platform",
    products: "project",
    "client-sites": "project",
};

const LEVELS = [
    ["organization", "The organization"],
    ["platform", "The platform"],
    ["project", "The projects"],
] as const;

function observedText(o: Observation): string {
    if ("repository" in o)
        return `the repository \`${o.repository}\` of the facts`;
    if ("facts" in o) return `the set \`${o.facts}\` of the facts`;
    return `the files ${o.files.map((f) => `\`${f}\``).join(", ")}`;
}

/** The generated half of the page that explains the model: every component by level, and every kind of evidence in use. */
export function componentsPage(model: Model): string {
    const byComponent = new Map<string, number>();
    const byKind = new Map<string, number>();
    for (const control of Object.values(model.controls)) {
        for (const c of new Set(componentsOf(control.applies)))
            byComponent.set(c, (byComponent.get(c) ?? 0) + 1);
        const kinds = new Set(
            leaves(control.evidence).map(
                (l) => l.replace(/^client-sites\//, "").split(":")[0] ?? l,
            ),
        );
        for (const k of kinds) byKind.set(k, (byKind.get(k) ?? 0) + 1);
    }
    const lines = [
        "<!-- Generated by mise run compliance:generate; never edit by hand. -->",
        "",
        "# The components of compliance",
        "",
        "Every component of `shared/compliance/components.cue`, by level, with how its instances are found and how many controls name it; then every kind of evidence the controls use. What these words mean: [how compliance is organized](how-compliance-is-organized.md).",
        "",
    ];
    for (const [level, heading] of LEVELS) {
        lines.push(`## ${heading}`, "");
        for (const [name, c] of Object.entries(model.components)) {
            const of = LEVEL_OF_SCOPE[c.scope];
            if (of === undefined)
                throw new Error(
                    `${COMPONENTS_PAGE_PATH}: the scope ${c.scope} of component ${name} has no level`,
                );
            if (of !== level) continue;
            lines.push(
                `- \`${name}\`: ${c.title}. Scope \`${c.scope}\`; found in ${observedText(c.observed_by)}; named by ${String(byComponent.get(name) ?? 0)} ${byComponent.get(name) === 1 ? "control" : "controls"}.`,
            );
        }
        lines.push("");
    }
    lines.push("## The kinds of evidence in use", "");
    for (const [kind, n] of [...byKind].toSorted(([a], [b]) =>
        a.localeCompare(b),
    ))
        lines.push(
            `- \`${kind}\`: ${String(n)} ${n === 1 ? "control" : "controls"}.`,
        );
    lines.push("");
    return lines.join("\n");
}

/** What is wrong with the committed page: absent, or not what the model gives, naming the components it lacks. */
export function componentsPageFaults(
    model: Model,
    committed: string | null,
): string[] {
    if (committed === null)
        return [
            `${COMPONENTS_PAGE_PATH} is missing: run mise run compliance:generate and commit it`,
        ];
    if (committed === componentsPage(model)) return [];
    const lacking = Object.keys(model.components).filter(
        (name) => !committed.includes(`- \`${name}\`: `),
    );
    return [
        `${COMPONENTS_PAGE_PATH} is not what the model gives${lacking.length > 0 ? ` (it lacks ${lacking.join(", ")})` : ""}: run mise run compliance:generate and commit it`,
    ];
}

// ---- Readers of what lies outside the tree ---------------------------------------------

/** The days left on the TLS certificate of `host`, or null when it cannot be read. */
export function certificateDaysLeft(
    host: string,
    now: number,
): Promise<number | null> {
    return new Promise((resolve) => {
        const socket = connect(
            { host, port: 443, servername: host, timeout: 10_000 },
            () => {
                const until = Date.parse(socket.getPeerCertificate().valid_to);
                socket.end();
                resolve(
                    Number.isNaN(until)
                        ? null
                        : Math.floor((until - now) / DAY_MS),
                );
            },
        );
        socket.on("error", () => resolve(null));
        socket.on("timeout", () => {
            socket.destroy();
            resolve(null);
        });
    });
}

/** The hosts the expiry evidence of the model names. */
export function expiryHosts(model: Model): string[] {
    const hosts = new Set<string>();
    const walk = (e: Evidence): void => {
        if (e.kind === "expiry") hosts.add(e.host);
        if (e.kind === "parts") e.parts.forEach(walk);
    };
    Object.values(model.controls).forEach((c) => walk(c.evidence));
    return [...hosts].toSorted();
}

// ---- The shape of every kind (the contract test) --------------------------------------

/** Keys that would carry a status or an applicability written by hand. */
const HAND_WRITTEN = [
    "status",
    "applicable",
    "applicability",
    "met",
    "exception",
    "verify",
];
const DATE = /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/;
const QUOTED = /^«.+»$/s;
const text = (v: unknown): boolean => typeof v === "string" && v.trim() !== "";

function conditionFaults(c: unknown, model: Model, at: string): string[] {
    if (c === null || typeof c !== "object" || Array.isArray(c))
        return [`${at}: no applicability condition`];
    const r = c as Record<string, unknown>;
    const keys = Object.keys(r);
    if (keys.length !== 1)
        return [
            `${at}: a condition has one operator, not ${keys.join(", ") || "none"}`,
        ];
    const [key] = keys;
    const v = r[key ?? ""];
    if (key === "component")
        return typeof v === "string" && v in model.components
            ? []
            : [`${at}: no component ${String(v)}`];
    if (key === "fact")
        return typeof v === "string" && v in model.facts
            ? []
            : [`${at}: no fact ${String(v)}`];
    if (key === "detected")
        return typeof v === "string" && v in model.detectors
            ? []
            : [`${at}: no detector ${String(v)}`];
    if (key === "not") return conditionFaults(v, model, at);
    if (key === "all" || key === "any")
        return Array.isArray(v) && v.length >= 2
            ? v.flatMap((x) => conditionFaults(x, model, at))
            : [`${at}: ${key} needs two conditions or more`];
    return [`${at}: unknown operator ${String(key)}`];
}

const EVIDENCE_FIELDS: Readonly<Record<string, readonly string[]>> = {
    test: ["requirement"],
    scorecard: ["check"],
    attestation: ["attestation"],
    provider: ["provider"],
    "by-hand": ["entry", "attestation"],
    periodic: ["workflow", "cadence_days"],
    expiry: ["source", "host", "min_days"],
    private: ["record"],
    parts: ["parts"],
    "client-sites": ["evidence"],
    excepted: ["part_exception"],
    pending: ["planned", "requirement", "todo"],
};

function evidenceFaults(e: unknown, model: Model, at: string): string[] {
    if (e === null || typeof e !== "object" || Array.isArray(e))
        return [`${at}: no evidence link`];
    const r = e as Record<string, unknown>;
    const kind = String(r["kind"]);
    const fields = EVIDENCE_FIELDS[kind];
    if (fields === undefined)
        return [`${at}: unknown kind of evidence ${kind}`];
    const extra = Object.keys(r).filter(
        (k) => k !== "kind" && !fields.includes(k),
    );
    const found = [
        ...fields
            .filter((f) => r[f] === undefined)
            .map((f) => `${at}: ${kind} evidence has no ${f}`),
        ...extra.map(
            (k) => `${at}: ${kind} evidence has a field ${k} it does not take`,
        ),
    ];
    if (found.length > 0) return found;
    switch (kind) {
        case "attestation":
        case "by-hand":
            return String(r["attestation"]) in model.attestations
                ? []
                : [`${at}: no attestation ${String(r["attestation"])}`];
        case "provider":
            return String(r["provider"]) in model.providers
                ? []
                : [`${at}: no provider ${String(r["provider"])}`];
        case "private":
            return String(r["record"]) in model.private_records
                ? []
                : [`${at}: no private record ${String(r["record"])}`];
        case "periodic":
            return Number(r["cadence_days"]) > 0
                ? []
                : [`${at}: a cadence is a number of days above zero`];
        case "expiry":
            return Number(r["min_days"]) > 0
                ? []
                : [`${at}: an expiry needs a margin of days above zero`];
        case "parts": {
            const parts = r["parts"];
            return Array.isArray(parts) && parts.length >= 2
                ? parts.flatMap((p, i) =>
                      evidenceFaults(p, model, `${at} part ${String(i + 1)}`),
                  )
                : [`${at}: parts are two or more`];
        }
        case "client-sites":
            return evidenceFaults(r["evidence"], model, `${at} client-sites`);
        case "excepted":
            return String(r["part_exception"]) in model.part_exceptions
                ? []
                : [`${at}: no part exception ${String(r["part_exception"])}`];
        case "pending":
            return text(r["todo"])
                ? []
                : [`${at}: pending evidence says what to build`];
        default:
            return fields.every((f) => text(r[f]))
                ? []
                : [`${at}: ${kind} evidence has an empty field`];
    }
}

/** The contract every item and every record must hold: an item maps to one control, a control has a computed condition and an evidence link of a known kind in the shape of that kind, no status is written by hand, every human record carries the founder's quoted words and a date it ends. */
export function shapeFaults(model: Model): string[] {
    const found: string[] = [];
    for (const [framework, catalog] of Object.entries(model.catalogs)) {
        if (!text(catalog.version)) found.push(`${framework}: no version`);
        if (!DATE.test(catalog.read)) found.push(`${framework}: no day read`);
        for (const [id, item] of Object.entries(catalog.items)) {
            const at = `${framework} ${id}`;
            for (const key of Object.keys(item))
                if (HAND_WRITTEN.includes(key))
                    found.push(`${at}: ${key} is written by hand`);
            const control = model.controls[item.control];
            if (control === undefined) {
                found.push(`${at}: no control ${item.control}`);
                continue;
            }
            if (item.narrows !== undefined)
                found.push(...conditionFaults(item.narrows, model, at));
        }
    }
    for (const [id, control] of Object.entries(model.controls)) {
        const at = `control ${id}`;
        for (const key of Object.keys(control))
            if (HAND_WRITTEN.includes(key))
                found.push(`${at}: ${key} is written by hand`);
        found.push(...conditionFaults(control.applies, model, at));
        found.push(...evidenceFaults(control.evidence, model, at));
        for (const [p, param] of Object.entries(control.params)) {
            const values = Object.values(param.by_framework);
            const strictest =
                param.strictest === "max"
                    ? Math.max(...values)
                    : Math.min(...values);
            if (values.length === 0 || param.value !== strictest)
                found.push(
                    `${at}: parameter ${p} is not the strictest of its frameworks`,
                );
        }
    }
    for (const [name, c] of Object.entries(model.components))
        if (!text(c.scope)) found.push(`component ${name}: no scope`);
    const human = (
        kind: string,
        name: string,
        words: string,
        from: string,
        until: string,
    ): void => {
        if (!QUOTED.test(words))
            found.push(`${kind} ${name}: no words of the founder quoted`);
        if (!DATE.test(until) || (from !== "" && until < from))
            found.push(
                `${kind} ${name}: no day it ends after the day it was made`,
            );
    };
    for (const [n, a] of Object.entries(model.attestations)) {
        human("attestation", n, a.words, a.date, a.valid_until);
        if (!text(a.role) || !text(a.what))
            found.push(`attestation ${n}: no role or no act`);
    }
    for (const [n, e] of Object.entries(model.exceptions)) {
        human("exception", n, e.words, "", e.expires);
        if (!(e.compensating_control in model.controls))
            found.push(
                `exception ${n}: no compensating control ${e.compensating_control}`,
            );
    }
    for (const [n, e] of Object.entries(model.part_exceptions)) {
        human("part exception", n, e.words, "", e.expires);
        if (!(e.compensating_control in model.controls))
            found.push(
                `part exception ${n}: no compensating control ${e.compensating_control}`,
            );
        const control = model.controls[e.control];
        if (
            control === undefined ||
            !leaves(control.evidence).includes(`excepted:${n}`)
        )
            found.push(`part exception ${n}: no part of ${e.control} names it`);
    }
    for (const [n, p] of Object.entries(model.providers)) {
        if (!p.certificate_url.startsWith("https://"))
            found.push(`provider ${n}: no certificate address`);
        if (!text(p.theirs) || !text(p.ours))
            found.push(`provider ${n}: no split of the responsibility`);
        if (!DATE.test(p.review_by)) found.push(`provider ${n}: no review day`);
    }
    for (const [n, r] of Object.entries(model.private_records))
        if (!/^[0-9a-f]{64}$/.test(r.sha256))
            found.push(`private record ${n}: no digest`);
    return found;
}
