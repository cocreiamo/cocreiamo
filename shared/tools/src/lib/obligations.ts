// The organization of compliance by traits (shared/skills/organizing-compliance-by-traits/SKILL.md):
// what applies to a thing is computed from its facts and traits, never picked by hand. The model is
// shared/obligations (CUE), read here from its generated JSON.
import { createHash } from "node:crypto";

import {
    isoDay,
    DATED_COST_OF_DELAY,
    parse,
    recordText,
    text,
    titleSlug,
    type RecordText,
} from "../../../core/src/work.ts";

export type Owner = "client" | "us" | "provider" | "shared";
export type Country = "IT" | "EU-other" | "non-EU";
export type SizeClass =
    "micro" | "small" | "medium" | "large" | "public-body" | "ours";

export interface Param {
    readonly value: number;
    readonly unit: string;
    readonly stricter: "lower" | "higher";
}

export interface Select {
    readonly item: string;
    readonly owner: Owner;
    readonly params: Readonly<Record<string, Param>>;
}

export interface Profile {
    readonly title: string;
    readonly plain: string;
    readonly selects: readonly Select[];
    readonly review_by?: string;
}

export interface Facts {
    readonly countries: readonly Country[];
    readonly data_categories: readonly string[];
    readonly payments: boolean;
    readonly size_class: SizeClass;
    readonly sector: string;
}

export interface Responsibility {
    readonly controller: "client" | "us" | "none";
    readonly processor: "us" | "none";
    readonly providers: readonly string[];
    readonly client_owns: readonly string[];
    readonly we_own: readonly string[];
    readonly providers_own: readonly string[];
}

export interface Removal {
    readonly trait: string;
    readonly decision: string;
}

export interface Thing {
    readonly kind: string;
    readonly preset?: string;
    readonly facts: Facts;
    readonly traits: readonly string[];
    readonly removes: readonly Removal[];
    readonly responsibility: Responsibility;
    readonly owners: Readonly<Record<string, Owner>>;
}

export type Verified =
    | { readonly on: string; readonly note: string }
    | { readonly on: "no"; readonly reason: string };

export interface Tracked {
    readonly title: string;
    readonly sources: readonly {
        readonly url: string;
        readonly what: string;
    }[];
    readonly feeds: readonly string[];
    readonly next_review: string;
    readonly verified: Verified;
    readonly dates: readonly { readonly day: string; readonly what: string }[];
}

export interface Model {
    readonly layers: Readonly<Record<string, Profile>>;
    readonly traits: Readonly<Record<string, Profile>>;
    readonly presets: Readonly<Record<string, readonly string[]>>;
    readonly derived: Readonly<Record<string, string>>;
    readonly things: Readonly<Record<string, Thing>>;
    readonly tracked: Readonly<Record<string, Tracked>>;
    readonly legal: Readonly<
        Record<string, { readonly title: string; readonly source: string }>
    >;
}

/** The ids of the items of each catalog, by catalog id, and the title of each "<catalog>/<item>". */
export interface Catalogs {
    readonly items: ReadonlyMap<string, ReadonlySet<string>>;
    readonly titles: ReadonlyMap<string, string>;
}

// ---- Traits ---------------------------------------------------------------------------------------

/** The traits the facts bring, whatever the thing declares (the rules are named in `derived`). */
export function derivedTraits(
    facts: Facts,
    declared: ReadonlySet<string>,
): string[] {
    const out: string[] = [];
    if (facts.data_categories.length > 0) out.push("collects-personal-data");
    if (facts.payments) out.push("takes-payments");
    if (facts.data_categories.includes("health"))
        out.push("handles-health-data");
    if (facts.sector === "health") out.push("sector-health");
    if (facts.sector === "finance") out.push("sector-finance");
    if (facts.sector === "public-sector" || facts.size_class === "public-body")
        out.push("sector-public");
    if (facts.countries.includes("IT")) out.push("country-it");
    if (facts.size_class === "large") out.push("large-company-client");
    if (declared.has("sells-to-consumers") && facts.size_class !== "micro")
        out.push("eaa-service-provider");
    return out;
}

/**
 * The traits of a thing: its preset, what it adds and what its facts bring, less what it removes
 * with a decision. A trait the facts bring cannot be removed: the fact would have to change.
 */
export function traitsOf(
    thing: Thing,
    presets: Readonly<Record<string, readonly string[]>>,
): string[] {
    const start =
        thing.preset === undefined ? [] : (presets[thing.preset] ?? []);
    const removed = new Set(thing.removes.map((r) => r.trait));
    const declared = new Set(
        [...start, ...thing.traits].filter((t) => !removed.has(t)),
    );
    for (const t of derivedTraits(thing.facts, declared)) declared.add(t);
    return [...declared].toSorted();
}

export interface Obligation {
    readonly item: string;
    readonly owner: Owner;
    /** The traits (or layers) that bring it. */
    readonly from: readonly string[];
    readonly params: Readonly<Record<string, Param>>;
}

const stricterOf = (a: Param, b: Param): Param =>
    (a.stricter === "lower" ? b.value < a.value : b.value > a.value) ? b : a;

/** The union of what the profiles select: one obligation per item, the strictest parameter winning. */
export function union(
    profiles: readonly (readonly [string, Profile])[],
): Obligation[] {
    const byItem = new Map<
        string,
        { owner: Owner; from: string[]; params: Record<string, Param> }
    >();
    for (const [name, profile] of profiles)
        for (const s of profile.selects) {
            const seen = byItem.get(s.item);
            if (seen === undefined) {
                byItem.set(s.item, {
                    owner: s.owner,
                    from: [name],
                    params: { ...s.params },
                });
                continue;
            }
            if (!seen.from.includes(name)) seen.from.push(name);
            if (seen.owner !== s.owner) seen.owner = "shared";
            for (const [key, p] of Object.entries(s.params)) {
                const before = seen.params[key];
                seen.params[key] =
                    before === undefined ? p : stricterOf(before, p);
            }
        }
    return [...byItem.entries()]
        .toSorted(([a], [b]) => a.localeCompare(b))
        .map(([item, o]) => ({
            item,
            owner: o.owner,
            from: o.from,
            params: o.params,
        }));
}

/** The owner of an item for a thing: its override, else the default; a thing of ours has no client. */
export function ownerFor(thing: Thing, item: string, owner: Owner): Owner {
    const chosen = thing.owners[item] ?? owner;
    if (thing.kind === "client-project") return chosen;
    return chosen === "client" || chosen === "shared" ? "us" : chosen;
}

/** What applies to a thing because of its traits (the layers are inherited and listed apart). */
export function obligationsOf(model: Model, thing: Thing): Obligation[] {
    const profiles = traitsOf(thing, model.presets).flatMap((t) => {
        const p = model.traits[t];
        return p === undefined ? [] : [[t, p] as const];
    });
    return union(profiles).map((o) => ({
        ...o,
        owner: ownerFor(thing, o.item, o.owner),
    }));
}

// ---- The faults -----------------------------------------------------------------------------------

/** A thing with no traits, or one that names an unknown preset or trait, or removes without a decision. */
export function thingFaults(
    model: Pick<Model, "things" | "traits" | "presets">,
    decisionExists: (id: string) => boolean,
): string[] {
    const faults: string[] = [];
    for (const [id, thing] of Object.entries(model.things)) {
        if (thing.preset !== undefined && !(thing.preset in model.presets))
            faults.push(
                `${id} names the preset ${thing.preset}, which does not exist`,
            );
        for (const t of thing.traits)
            if (!(t in model.traits))
                faults.push(
                    `${id} declares the trait ${t}, which does not exist`,
                );
        for (const r of thing.removes)
            if (!decisionExists(r.decision))
                faults.push(
                    `${id} removes ${r.trait} under the decision ${r.decision}, which does not exist`,
                );
        if (traitsOf(thing, model.presets).length === 0)
            faults.push(`${id} is a thing with no traits`);
    }
    return faults;
}

/** A profile item that maps to no catalog item. */
export function mappingFaults(
    profiles: Readonly<Record<string, Profile>>,
    catalogs: Catalogs,
): string[] {
    const faults: string[] = [];
    for (const [name, profile] of Object.entries(profiles))
        for (const s of profile.selects) {
            const [catalog = "", item = ""] = s.item.split("/");
            const items = catalogs.items.get(catalog);
            if (items === undefined)
                faults.push(
                    `${name} selects ${s.item}, whose catalog ${catalog} does not exist`,
                );
            else if (!items.has(item))
                faults.push(
                    `${name} selects ${s.item}, which maps to no catalog item`,
                );
        }
    return faults;
}

/**
 * A trait that brings no obligation is flagged for review: it carries `review_by`, and past that day
 * it is a fault. One with no date is a fault at once.
 */
export function emptyTraitFaults(
    traits: Readonly<Record<string, Profile>>,
    today: string,
): string[] {
    const faults: string[] = [];
    for (const [name, p] of Object.entries(traits)) {
        if (p.selects.length > 0) continue;
        if (p.review_by === undefined)
            faults.push(
                `${name} is a trait with no mapped obligations and no review date`,
            );
        else if (p.review_by < today)
            faults.push(
                `${name} is a trait with no mapped obligations past its review ${p.review_by}`,
            );
    }
    return faults;
}

/** A tracked regulation past its review date, or one that feeds no layer or trait that exists. */
export function watchFaults(
    model: Pick<Model, "tracked" | "traits" | "layers">,
    today: string,
): string[] {
    const faults: string[] = [];
    for (const [id, r] of Object.entries(model.tracked)) {
        if (r.next_review < today)
            faults.push(
                `${id} is a tracked regulation past its review date ${r.next_review}`,
            );
        for (const f of r.feeds)
            if (!(f in model.traits) && !(f in model.layers))
                faults.push(`${id} feeds ${f}, which is no layer or trait`);
    }
    return faults;
}

/**
 * The anti-gaming rule: a trait that brought obligations to a thing at the base revision and no
 * longer does needs a removal under a decision of the founder. A thing deleted whole is the same.
 */
export function droppedTraitFaults(
    before: Pick<Model, "things" | "traits" | "presets">,
    after: Pick<Model, "things" | "traits" | "presets">,
): string[] {
    const faults: string[] = [];
    for (const [id, old] of Object.entries(before.things)) {
        const now = after.things[id];
        const had = traitsOf(old, before.presets).filter(
            (t) => (before.traits[t]?.selects.length ?? 0) > 0,
        );
        if (now === undefined) {
            if (had.length > 0)
                faults.push(
                    `${id} was removed with the obligations of ${had.join(", ")}; a decision of the founder is needed`,
                );
            continue;
        }
        const has = new Set(traitsOf(now, after.presets));
        const decided = new Set(now.removes.map((r) => r.trait));
        for (const t of had)
            if (!has.has(t) && !decided.has(t))
                faults.push(
                    `${id} dropped the trait ${t}, which brought obligations, without a decision of the founder`,
                );
    }
    return faults;
}

// ---- What a thing brings, in plain words ----------------------------------------------------------

const OWNER_WORDS: Readonly<Record<Owner, string>> = {
    client: "the client",
    us: "us",
    provider: "the provider",
    shared: "the client and us",
};

/** The obligations a thing brings, in plain words, for the founder before work starts. */
export function onboarding(model: Model, id: string, thing: Thing): string[] {
    const traits = traitsOf(thing, model.presets);
    const lines = [
        `${id}: ${traits.length} traits${thing.preset === undefined ? "" : ` (started from the preset ${thing.preset})`}, ${obligationsOf(model, thing).length} obligations on top of the organization and the platform.`,
    ];
    for (const t of traits) {
        const p = model.traits[t];
        if (p === undefined) continue;
        const owners = new Set(
            p.selects.map((s) => ownerFor(thing, s.item, s.owner)),
        );
        lines.push(
            `  - ${p.title}: ${p.plain} (carried by ${[...owners].map((o) => OWNER_WORDS[o]).join(", ")})`,
        );
    }
    const r = thing.responsibility;
    lines.push(
        `  - Personal data: the controller is ${r.controller === "us" ? "us" : r.controller === "client" ? "the client" : "nobody"}, the processor ${r.processor === "us" ? "us" : "nobody"}.`,
    );
    return lines;
}

const paramWords = (params: Readonly<Record<string, Param>>): string =>
    Object.entries(params)
        .map(([k, p]) => `${k.replaceAll("_", " ")} ${p.value} ${p.unit}`)
        .join("; ");

/** The statement of applicability of a thing, in Markdown: also a deliverable for the client. */
export function statement(
    model: Model,
    id: string,
    thing: Thing,
    catalogs: Catalogs,
): string {
    const f = thing.facts;
    const r = thing.responsibility;
    const out = [
        `# Statement of applicability: ${id}`,
        "",
        "Computed from the facts and traits declared; nothing here is chosen by hand.",
        "",
        "## Facts",
        "",
        `- Countries: ${f.countries.join(", ")}`,
        `- Personal data: ${f.data_categories.length === 0 ? "none" : f.data_categories.join(", ")}`,
        `- Payments: ${f.payments ? "yes" : "no"}`,
        `- Size class: ${f.size_class}`,
        `- Sector: ${f.sector}`,
        `- Traits: ${traitsOf(thing, model.presets).join(", ")}`,
        "",
        "## Who is responsible",
        "",
        `- Controller of personal data: ${r.controller}; processor: ${r.processor}.`,
        `- The client owns: ${r.client_owns.length === 0 ? "nothing of this thing" : r.client_owns.join("; ")}.`,
        `- We own: ${r.we_own.join("; ")}.`,
        `- The providers (${r.providers.join(", ")}) own: ${r.providers_own.join("; ")}.`,
        "",
        "## Inherited from the organization and the platform",
        "",
        ...Object.values(model.layers).map((l) => `- ${l.title}: ${l.plain}`),
        "",
        "## Brought by the traits",
        "",
        "| Item | What | Owner | Parameters | Because of |",
        "| --- | --- | --- | --- | --- |",
        ...obligationsOf(model, thing).map(
            (o) =>
                `| ${o.item} | ${catalogs.titles.get(o.item) ?? ""} | ${o.owner} | ${paramWords(o.params)} | ${o.from.join(", ")} |`,
        ),
    ];
    return `${out.join("\n")}\n`;
}

// ---- The regulatory watch -------------------------------------------------------------------------

export const AUTHOR = "platform / regulatory-watch (script)";
export const LEAD_DAYS = 30;
const DAY_MS = 86_400_000;

export interface Watched {
    readonly source: string;
    readonly day: string;
    readonly title: string;
    readonly what: string;
    readonly action: string;
}

/** The SHA-256 of a page's text: tags, scripts and runs of white space removed. */
export function pageDigest(html: string): string {
    const textOnly = html
        .replace(/<script[\s\S]*?<\/script[^>]*>/gi, " ")
        .replace(/<style[\s\S]*?<\/style[^>]*>/gi, " ")
        .replace(/<[^>]+>/g, " ")
        .replace(/\s+/g, " ")
        .trim();
    return createHash("sha256").update(textOnly).digest("hex");
}

/**
 * What the watch files: a review within its lead time, a key date within it, and a source whose
 * digest differs from the one last recorded. A URL that could not be read is absent from `now`.
 */
export function watched(
    tracked: Readonly<Record<string, Tracked>>,
    today: string,
    recorded: ReadonlyMap<string, string>,
    now: ReadonlyMap<string, string>,
): Watched[] {
    const horizon = isoDay(new Date(Date.parse(today) + LEAD_DAYS * DAY_MS));
    const found: Watched[] = [];
    for (const [id, r] of Object.entries(tracked)) {
        if (r.next_review <= horizon)
            found.push({
                source: `regulatory-watch:${id}:review:${r.next_review}`,
                day: r.next_review,
                title: `Review the regulation: ${r.title}`,
                what: `${r.title} is to be read again at its sources by ${r.next_review}; it feeds ${r.feeds.join(", ")}.`,
                action: `Read ${r.sources.map((s) => s.url).join(", ")}; update its dates and the traits it feeds; set a new next_review.`,
            });
        for (const d of r.dates)
            if (today <= d.day && d.day <= horizon)
                found.push({
                    source: `regulatory-watch:${id}:date:${d.day}`,
                    day: d.day,
                    title: `Coming into force: ${d.what}`,
                    what: `${r.title}: ${d.what} on ${d.day}.`,
                    action: "Check that every thing whose traits it feeds meets the obligation by that day.",
                });
        for (const s of r.sources) {
            const before = recorded.get(s.url);
            const after = now.get(s.url);
            if (before === undefined || after === undefined || before === after)
                continue;
            found.push({
                source: `regulatory-watch:${id}:source:${after.slice(0, 12)}`,
                day: today,
                title: `A tracked source changed: ${r.title}`,
                what: `The text of ${s.url} differs from the one read last.`,
                action: "Read what changed and update the traits it feeds, its dates and its next review.",
            });
        }
    }
    return found;
}

/** The new work records, none for a source already filed. */
export function watchRecords(
    existing: readonly RecordText[],
    items: readonly Watched[],
    today: string,
): RecordText[] {
    const taken = new Set<string>();
    const stems = new Set(existing.map(([stem]) => stem));
    for (const [, content] of existing) {
        const parsed = parse(content);
        if (parsed === null) continue;
        const source = text(parsed.fields, "source");
        if (source !== undefined) taken.add(source);
    }
    const made: RecordText[] = [];
    for (const item of items) {
        if (taken.has(item.source)) continue;
        taken.add(item.source);
        let stem = `${today}-${titleSlug(item.title)}`;
        for (let n = 2; stems.has(stem); n += 1)
            stem = `${today}-${titleSlug(item.title)}-${n}`;
        stems.add(stem);
        made.push([
            stem,
            recordText({
                kind: "work-item",
                owner: "platform",
                author: AUTHOR,
                created: today,
                title: item.title,
                description: `${item.what}\n\nWhat to do: ${item.action}\n\nAcceptance: shared/obligations/watch.cue no longer names this occurrence as pending.`,
                due: item.day,
                source: item.source,
                costOfDelay: DATED_COST_OF_DELAY,
                reason: "finding the compliance that applies is the organization's job; the watch is its schedule",
                note: `opened by obligations:scan from ${item.source}`,
            }),
        ]);
    }
    return made;
}

// ---- The catalogs ---------------------------------------------------------------------------------

export interface CatalogFile {
    readonly framework: { readonly id: string };
    readonly item: readonly { readonly id: string; readonly title: string }[];
}

/** The catalogs: each readiness checklist by its framework id, and the legal catalog as "legal". */
export function catalogsFrom(
    files: readonly CatalogFile[],
    legal: Readonly<Record<string, { readonly title: string }>>,
): Catalogs {
    const items = new Map<string, Set<string>>();
    const titles = new Map<string, string>();
    for (const file of files) {
        items.set(file.framework.id, new Set(file.item.map((i) => i.id)));
        for (const i of file.item)
            titles.set(`${file.framework.id}/${i.id}`, i.title);
    }
    items.set("legal", new Set(Object.keys(legal)));
    for (const [id, o] of Object.entries(legal))
        titles.set(`legal/${id}`, o.title);
    return { items, titles };
}

/** The catalogs of the compliance engine (`compliance.json`), in the shape `catalogsFrom` reads. */
export function engineCatalogFiles(
    catalogs: Readonly<
        Record<
            string,
            {
                readonly items: Readonly<
                    Record<string, { readonly title: string }>
                >;
            }
        >
    >,
): CatalogFile[] {
    return Object.entries(catalogs).map(([id, c]) => ({
        framework: { id },
        item: Object.entries(c.items).map(([item, i]) => ({
            id: item,
            title: i.title,
        })),
    }));
}
