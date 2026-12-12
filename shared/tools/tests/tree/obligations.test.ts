import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    catalogsFrom,
    droppedTraitFaults,
    emptyTraitFaults,
    mappingFaults,
    obligationsOf,
    onboarding,
    pageDigest,
    statement,
    thingFaults,
    traitsOf,
    union,
    watched,
    watchFaults,
    watchRecords,
    engineCatalogFiles,
    type Model,
    type Profile,
    type Thing,
} from "../../src/lib/obligations.ts";

const ROOT = resolve(import.meta.dirname, "..", "..", "..", "..");
const today = new Date().toISOString().slice(0, 10);
const model = JSON.parse(
    readFileSync(join(ROOT, "shared/obligations/generated/model.json"), "utf8"),
) as Model;
const engine = JSON.parse(
    readFileSync(
        join(ROOT, "shared/core/src/generated/compliance.json"),
        "utf8",
    ),
) as { catalogs: Parameters<typeof engineCatalogFiles>[0] };
const catalogs = catalogsFrom(engineCatalogFiles(engine.catalogs), model.legal);
const decisionExists = (id: string): boolean =>
    existsSync(join(ROOT, "architecture/decisions", `${id}.md`));

const profile = (selects: Profile["selects"], extra = {}): Profile => ({
    title: "t",
    plain: "p",
    selects,
    ...extra,
});
const sel = (item: string, params = {}): Profile["selects"][number] => ({
    item,
    owner: "us",
    params,
});
const thing = (extra: Partial<Thing> = {}): Thing => ({
    kind: "client-project",
    facts: {
        countries: ["EU-other"],
        data_categories: [],
        payments: false,
        size_class: "small",
        sector: "none",
    },
    traits: [],
    removes: [],
    responsibility: {
        controller: "client",
        processor: "none",
        providers: [],
        client_owns: [],
        we_own: [],
        providers_own: [],
    },
    owners: {},
    ...extra,
});
const tiny = {
    traits: {
        web: profile([sel("legal/ECD-5")]),
        plugins: profile([sel("legal/OWASP-WP")]),
    },
    presets: { site: ["web"] },
};

fitness("everyThingDeclaresItsTraits", {
    check: (m: Pick<Model, "things" | "traits" | "presets">) =>
        thingFaults(m, decisionExists),
    conforming: model,
    violating: {
        input: {
            ...tiny,
            things: {
                bare: thing(),
                odd: thing({
                    preset: "shop",
                    traits: ["web", "teleport"],
                    removes: [{ trait: "web", decision: "2026-01-01-nothing" }],
                }),
            },
        },
        violations: [
            "bare is a thing with no traits",
            "odd names the preset shop, which does not exist",
            "odd declares the trait teleport, which does not exist",
            "odd removes web under the decision 2026-01-01-nothing, which does not exist",
        ],
    },
});

fitness("everyProfileItemMapsToACatalogItem", {
    check: (profiles: Record<string, Profile>) =>
        mappingFaults(profiles, catalogs),
    conforming: { ...model.layers, ...model.traits },
    violating: {
        input: {
            web: profile([
                sel("gdpr/GDPR-13"),
                sel("gdpr/GDPR-999"),
                sel("nowhere/X-1"),
            ]),
        },
        violations: [
            "web selects gdpr/GDPR-999, which maps to no catalog item",
            "web selects nowhere/X-1, whose catalog nowhere does not exist",
        ],
    },
});

fitness("everyTrackedRegulationIsReviewedByItsDate", {
    check: (m: Pick<Model, "tracked" | "traits" | "layers">) =>
        watchFaults(m, today),
    conforming: model,
    violating: {
        input: {
            layers: {},
            traits: tiny.traits,
            tracked: {
                old: {
                    title: "An old law",
                    sources: [{ url: "https://example.org", what: "it" }],
                    feeds: ["web", "ghost"],
                    next_review: "2020-01-01",
                    verified: { on: "no", reason: "a test" },
                    dates: [],
                },
            },
        },
        violations: [
            "old is a tracked regulation past its review date 2020-01-01",
            "old feeds ghost, which is no layer or trait",
        ],
    },
});

fitness("aTraitWithoutObligationsIsReviewedByItsDate", {
    check: (traits: Record<string, Profile>) => emptyTraitFaults(traits, today),
    conforming: model.traits,
    violating: {
        input: {
            fresh: profile([], { review_by: "2999-01-01" }),
            late: profile([], { review_by: "2020-01-01" }),
            undated: profile([]),
        },
        violations: [
            "late is a trait with no mapped obligations past its review 2020-01-01",
            "undated is a trait with no mapped obligations and no review date",
        ],
    },
});

fitness("aDroppedTraitNeedsADecisionOfTheFounder", {
    check: (after: Pick<Model, "things" | "traits" | "presets">) =>
        droppedTraitFaults(
            {
                ...tiny,
                things: {
                    a: thing({ preset: "site", traits: ["plugins"] }),
                    b: thing({ traits: ["web"] }),
                },
            },
            after,
        ),
    conforming: {
        ...tiny,
        things: {
            a: thing({
                preset: "site",
                traits: [],
                removes: [
                    {
                        trait: "plugins",
                        decision:
                            "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt",
                    },
                ],
            }),
            b: thing({ traits: ["web"] }),
        },
    },
    violating: {
        input: { ...tiny, things: { a: thing({ preset: "site" }) } },
        violations: [
            "a dropped the trait plugins, which brought obligations, without a decision of the founder",
            "b was removed with the obligations of web; a decision of the founder is needed",
        ],
    },
});

describe("the obligations of a thing", () => {
    test("the strictest parameter wins whichever trait brings it", () => {
        const [o] = union([
            [
                "a",
                profile([
                    sel("x/1", {
                        days: { value: 30, unit: "days", stricter: "lower" },
                    }),
                ]),
            ],
            [
                "b",
                profile([
                    sel("x/1", {
                        days: { value: 7, unit: "days", stricter: "lower" },
                        years: { value: 5, unit: "years", stricter: "higher" },
                    }),
                ]),
            ],
            [
                "c",
                profile([
                    sel("x/1", {
                        days: { value: 14, unit: "days", stricter: "lower" },
                        years: { value: 10, unit: "years", stricter: "higher" },
                    }),
                ]),
            ],
        ]);
        expect(o?.params["days"]?.value).toBe(7);
        expect(o?.params["years"]?.value).toBe(10);
        expect(o?.from).toEqual(["a", "b", "c"]);
    });

    test("two static sites differ by their traits, and a preset neither forces nor hides", () => {
        const plain = thing({ preset: "static-site" });
        const shop = thing({
            preset: "static-site",
            traits: ["sells-to-consumers"],
            facts: { ...plain.facts, payments: true },
        });
        expect(traitsOf(plain, model.presets)).toEqual(["serves-public-eu"]);
        expect(traitsOf(shop, model.presets)).toEqual([
            "eaa-service-provider",
            "sells-to-consumers",
            "serves-public-eu",
            "takes-payments",
        ]);
        expect(obligationsOf(model, shop).length).toBeGreaterThan(
            obligationsOf(model, plain).length,
        );
    });

    test("a trait the facts bring cannot be removed, and a microenterprise brings no accessibility act", () => {
        const micro = thing({
            traits: ["sells-to-consumers"],
            removes: [{ trait: "collects-personal-data", decision: "x" }],
            facts: {
                countries: ["IT"],
                data_categories: ["contact"],
                payments: false,
                size_class: "micro",
                sector: "health",
            },
        });
        expect(traitsOf(micro, model.presets)).toEqual([
            "collects-personal-data",
            "country-it",
            "sector-health",
            "sells-to-consumers",
        ]);
    });

    test("on a thing of ours the client's share is ours", () => {
        const ours = thing({ kind: "own-site", traits: ["serves-public-eu"] });
        expect(new Set(obligationsOf(model, ours).map((o) => o.owner))).toEqual(
            new Set(["us"]),
        );
    });

    test("the statement and the onboarding are computed from the same traits", () => {
        const anima = model.things["anima"];
        if (anima === undefined) throw new Error("anima declares no facts");
        const text = statement(model, "anima", anima, catalogs);
        expect(text).toContain("| cra/CRA-13-8-support |");
        expect(text).toContain("support years 5 years");
        expect(onboarding(model, "anima", anima)[0]).toContain(
            "anima: 8 traits",
        );
    });
});

describe("the regulatory watch", () => {
    const tracked = {
        law: {
            title: "A law",
            sources: [{ url: "https://example.org/a", what: "it" }],
            feeds: ["web"],
            next_review: "2027-01-05",
            verified: { on: "2026-12-10", note: "read" },
            dates: [{ day: "2026-12-20", what: "applies" }],
        },
    };
    test("a review or a date within the lead time and a changed source each file one record, once", () => {
        const items = watched(
            tracked,
            "2026-12-10",
            new Map([["https://example.org/a", "aaa"]]),
            new Map([["https://example.org/a", "bbb"]]),
        );
        expect(items.map((i) => i.source)).toEqual([
            "regulatory-watch:law:review:2027-01-05",
            "regulatory-watch:law:date:2026-12-20",
            "regulatory-watch:law:source:bbb",
        ]);
        const first = watchRecords([], items, "2026-12-10");
        expect(first).toHaveLength(3);
        expect(watchRecords(first, items, "2026-12-11")).toEqual([]);
    });
    test("a source read for the first time, or not read, files nothing", () => {
        const items = watched(
            { law: { ...tracked.law, next_review: "2027-06-01", dates: [] } },
            "2026-12-10",
            new Map(),
            new Map([["https://example.org/a", "bbb"]]),
        );
        expect(items).toEqual([]);
    });
});

describe("the digest of a page", () => {
    test("a script or style block closed by a tag with attributes or white space is removed whole", () => {
        const plain = pageDigest("<p>same text</p>");
        expect(
            pageDigest("<p>same text</p><script>var a = 1;</script\t\n bar>"),
        ).toBe(plain);
        expect(
            pageDigest("<p>same text</p><style>p { color: red }</style foo>"),
        ).toBe(plain);
    });
});
