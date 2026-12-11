// The engine of compliance computed from facts, on small models.
import { expect, test } from "vitest";

import { fitness } from "../../core/src/testing.ts";
import {
    type Assessed,
    assess,
    assessmentResults,
    componentDefinition,
    componentsPage,
    componentsPageFaults,
    type Evidence,
    faults,
    judge,
    lapsing,
    type Model,
    newlyApplicable,
    type Observed,
    type Readings,
    scopeFaults,
    shapeFaults,
    snapshot,
    statementOfApplicability,
    weakenings,
} from "../src/lib/compliance.ts";
import { weeklySection } from "../src/lib/compliance-run.ts";

const TODAY = "2026-12-10";

function model(over: Partial<Model> = {}): Model {
    return {
        components: {
            organization: {
                title: "o",
                scope: "organization",
                observed_by: { facts: "organization" },
            },
            "container-image": {
                title: "c",
                scope: "public-monorepo",
                observed_by: { files: ["**/Containerfile"] },
            },
        },
        detectors: {
            "payment-sdk": {
                title: "p",
                files: ["**/package.json"],
                pattern: "stripe",
            },
        },
        facts: {
            "takes-payments": {
                state: "asked",
                question: "q",
                contradicted_by: ["payment-sdk"],
            },
        },
        controls: {
            "policies-exist": {
                title: "t",
                scf: [],
                applies: { component: "organization" },
                evidence: { kind: "test", requirement: "policiesExist" },
                params: {},
            },
            "images-are-scanned": {
                title: "t",
                scf: [],
                applies: { component: "container-image" },
                evidence: {
                    kind: "pending",
                    planned: "test",
                    requirement: "imagesAreScanned",
                    todo: "scan the images",
                },
                params: {},
            },
        },
        catalogs: {
            f: {
                name: "F",
                version: "1",
                read: TODAY,
                items: {
                    "F-1": {
                        title: "Policies",
                        level: "l",
                        control: "policies-exist",
                    },
                    "F-2": {
                        title: "Images",
                        level: "l",
                        control: "images-are-scanned",
                    },
                },
            },
        },
        attestations: {},
        providers: {},
        private_records: {},
        exceptions: {},
        part_exceptions: {},
        weakenings: {},
        ...over,
    };
}

function readings(over: Partial<Readings> = {}): Readings {
    return {
        today: TODAY,
        titles: new Set([
            "test_policies_exist",
            "test_policies_exist_detects_violation",
        ]),
        requirements: new Set(["policiesExist", "imagesAreScanned"]),
        verifications: {},
        byHand: new Set(["the console"]),
        runs: { "backup.yml": "2026-12-08" },
        certificates: { "example.org": 40 },
        scorecard: null,
        ...over,
    };
}

const none: Observed = {
    components: { organization: 1, "container-image": 0 },
    detections: { "payment-sdk": [] },
};
const withImage: Observed = {
    ...none,
    components: { organization: 1, "container-image": 1 },
};

fitness("complianceItemsAreComputedFromFacts", {
    check: (m: Model) => shapeFaults(m),
    conforming: model(),
    violating: {
        input: model({
            controls: {
                ...model().controls,
                "policies-exist": {
                    title: "t",
                    scf: [],
                    applies: { all: [{ component: "organization" }] },
                    evidence: {
                        kind: "periodic",
                        workflow: "backup.yml",
                    } as unknown as Evidence,
                    params: {},
                },
            },
            catalogs: {
                f: {
                    name: "F",
                    version: "1",
                    read: TODAY,
                    items: {
                        "F-1": {
                            title: "Policies",
                            level: "l",
                            control: "policies-exist",
                            status: "met",
                        } as never,
                        "F-2": {
                            title: "Images",
                            level: "l",
                            control: "no-such-control",
                        },
                    },
                },
            },
        }),
        violations: [
            "f F-1: status is written by hand",
            "f F-2: no control no-such-control",
            "control policies-exist: all needs two conditions or more",
            "control policies-exist: periodic evidence has no cadence_days",
        ],
    },
});

const fresh = {
    role: "founder",
    what: "management review",
    date: "2026-12-01",
    words: "«sì»",
    valid_until: "2027-12-01",
};
const lapsed = { ...fresh, valid_until: "2026-12-09" };
const kinds = (r: Readings, m: Model): Record<string, boolean> => ({
    test: judge({ kind: "test", requirement: "policiesExist" }, m, r).met,
    attestation: judge({ kind: "attestation", attestation: "review" }, m, r)
        .met,
    provider: judge({ kind: "provider", provider: "host" }, m, r).met,
    "by-hand": judge(
        { kind: "by-hand", entry: "the console", attestation: "review" },
        m,
        r,
    ).met,
    periodic: judge(
        { kind: "periodic", workflow: "backup.yml", cadence_days: 7 },
        m,
        r,
    ).met,
    expiry: judge(
        {
            kind: "expiry",
            source: "tls-certificate",
            host: "example.org",
            min_days: 30,
        },
        m,
        r,
    ).met,
    private: judge({ kind: "private", record: "dpa" }, m, r).met,
    parts: judge(
        {
            kind: "parts",
            parts: [
                { kind: "test", requirement: "policiesExist" },
                { kind: "attestation", attestation: "review" },
            ],
        },
        m,
        r,
    ).met,
});
const holding = model({
    attestations: { review: fresh },
    providers: {
        host: {
            name: "Host",
            standard: "ISO/IEC 27001",
            certificate_url: "https://h",
            theirs: "a",
            ours: "b",
            review_by: "2027-06-01",
        },
    },
    private_records: {
        dpa: {
            where: "private-monorepo",
            sha256: "a".repeat(64),
            signed_by: "founder",
            date: "2026-12-01",
            valid_until: "2027-12-01",
        },
    },
});
const stale = model({
    attestations: { review: lapsed },
    providers: {
        host: {
            name: "Host",
            standard: "ISO/IEC 27001",
            certificate_url: "https://h",
            theirs: "a",
            ours: "b",
            review_by: "2026-12-01",
        },
    },
    private_records: {
        dpa: {
            where: "private-monorepo",
            sha256: "a".repeat(64),
            signed_by: "founder",
            date: "2026-11-01",
            valid_until: "2026-12-01",
        },
    },
});

fitness("complianceEvidenceCountsOnlyWhileItHolds", {
    check: ([m, r]: readonly [Model, Readings]) =>
        Object.entries(kinds(r, m))
            .filter(([, met]) => !met)
            .map(([kind]) => kind),
    conforming: [holding, readings()] as const,
    violating: {
        input: [
            stale,
            readings({
                titles: new Set(["test_policies_exist"]),
                runs: { "backup.yml": "2026-11-01" },
                certificates: { "example.org": 5 },
            }),
        ] as const,
        violations: [
            "test",
            "attestation",
            "provider",
            "by-hand",
            "periodic",
            "expiry",
            "private",
            "parts",
        ],
    },
});

const answeredFalse = model({
    facts: {
        "takes-payments": {
            state: "answered",
            question: "q",
            contradicted_by: ["payment-sdk"],
            value: false,
            decision: "architecture/decisions/d.md",
            review_by: "2027-12-01",
        },
    },
    controls: {
        ...model().controls,
        "images-are-scanned": {
            ...model().controls["images-are-scanned"],
            applies: { fact: "takes-payments" },
        } as Model["controls"][string],
    },
});

fitness("aNegativeFactIsCheckedByItsDetectors", {
    check: ([m, o]: readonly [Model, Observed]) => [
        ...faults(
            m,
            o,
            readings(),
            () => true,
            () => "",
        ),
    ],
    conforming: [answeredFalse, none] as const,
    violating: {
        input: [
            answeredFalse,
            { ...none, detections: { "payment-sdk": ["package.json"] } },
        ] as const,
        violations: [
            "fact takes-payments is declared false, but payment-sdk finds package.json",
        ],
    },
});

test("an unanswered fact makes the items that read it assumed applicable", () => {
    const asked = model({ controls: answeredFalse.controls });
    const applicability = (m: Model): string[] =>
        assess(m, none, readings())
            .filter((a) => a.id === "F-2")
            .map((a) => a.applicability);
    expect(applicability(asked)).toEqual(["assumed"]);
    expect(applicability(answeredFalse)).toEqual(["not-applicable"]);
});

fitness("anItemThatStartsToApplyHoldsTheChange", {
    check: (observed: Observed) => {
        const m = model();
        const r = readings();
        const before = snapshot(m, assess(m, none, r));
        const now = assess(m, observed, r);
        return newlyApplicable(before, snapshot(m, now), now).map(
            (c) => `${c.id}: ${c.what}`,
        );
    },
    conforming: none,
    violating: {
        input: withImage,
        violations: ["F-2: this now applies: Images. Do: scan the images"],
    },
});

fitness("weakeningAComplianceItemNeedsAFounderDecision", {
    check: (m: Model) => {
        const base = model();
        const before = snapshot(base, assess(base, withImage, readings()));
        const after = snapshot(m, assess(m, withImage, readings()));
        return [
            ...weakenings(before, after, m).map((c) => `${c.id}: ${c.what}`),
            ...faults(
                m,
                withImage,
                readings(),
                () => true,
                () => "a decision about F-1 and F-2",
            ),
        ];
    },
    conforming: model({
        controls: {
            ...model().controls,
            "policies-exist": {
                ...model().controls["policies-exist"],
                evidence: {
                    kind: "pending",
                    planned: "test",
                    requirement: "x",
                    todo: "y",
                },
            } as Model["controls"][string],
        },
        weakenings: {
            w: {
                item: "F-1",
                what: "the test moves",
                decision: "architecture/decisions/d.md",
            },
        },
    }),
    violating: {
        input: model({
            controls: {
                ...model().controls,
                "policies-exist": {
                    ...model().controls["policies-exist"],
                    evidence: {
                        kind: "pending",
                        planned: "test",
                        requirement: "x",
                        todo: "y",
                    },
                } as Model["controls"][string],
                "images-are-scanned": {
                    ...model().controls["images-are-scanned"],
                    applies: { fact: "takes-payments" },
                } as Model["controls"][string],
            },
            facts: answeredFalse.facts,
        }),
        violations: [
            "F-1: the evidence test:policiesExist was removed",
            "F-2: the item stops applying",
        ],
    },
});

const excepted = (expires: string): Model =>
    model({
        exceptions: {
            e: {
                item: "F-2",
                decision: "architecture/decisions/d.md",
                owner_role: "founder",
                reason: "r",
                compensating_control: "policies-exist",
                words: "«sì»",
                expires,
            },
        },
    });

fitness("anExceptionIsCountedApartAndNeverMet", {
    check: (m: Model) =>
        assess(m, withImage, readings())
            .map((a: Assessed) => `${a.id} ${a.status}`)
            .filter((s) => !["F-1 met", "F-2 excepted"].includes(s)),
    conforming: excepted("2027-01-01"),
    violating: { input: excepted("2026-12-01"), violations: ["F-2 unmet"] },
});

const partExcepted = (expires: string, other: Evidence): Model =>
    model({
        controls: {
            ...model().controls,
            "images-are-scanned": {
                ...model().controls["images-are-scanned"],
                evidence: {
                    kind: "parts",
                    parts: [other, { kind: "excepted", part_exception: "p" }],
                },
            } as Model["controls"][string],
        },
        part_exceptions: {
            p: {
                control: "images-are-scanned",
                decision: "architecture/decisions/d.md",
                owner_role: "founder",
                reason: "r",
                compensating_control: "policies-exist",
                words: "«sì»",
                expires,
            },
        },
    });

test("an exception of one part excepts its item only while it is fresh and every other part is met", () => {
    const status = (m: Model): string | undefined =>
        assess(m, withImage, readings()).find((a) => a.id === "F-2")?.status;
    const met: Evidence = { kind: "test", requirement: "policiesExist" };
    const open: Evidence = {
        kind: "pending",
        planned: "by-hand",
        requirement: "imagesAreScanned",
        todo: "t",
    };
    expect(status(partExcepted("2027-01-01", met))).toBe("excepted");
    expect(status(partExcepted("2026-12-01", met))).toBe("unmet");
    expect(status(partExcepted("2027-01-01", open))).toBe("unmet");
    expect(shapeFaults(partExcepted("2027-01-01", met))).toEqual([]);
    expect(
        shapeFaults({
            ...partExcepted("2027-01-01", met),
            part_exceptions: {},
        }),
    ).toEqual(["control images-are-scanned part 2: no part exception p"]);
    expect(lapsing(partExcepted("2026-12-20", met), TODAY)).toContain(
        "part exception p (images-are-scanned) ends on 2026-12-20",
    );
});

fitness("theAuditorOutputIsGeneratedFromTheAssessment", {
    check: (m: Model) => {
        const assessed = assess(m, withImage, readings());
        const results = JSON.stringify(assessmentResults(assessed, TODAY));
        const definition = JSON.stringify(componentDefinition(m, TODAY));
        const soa = statementOfApplicability(m, assessed, TODAY);
        const found: string[] = [];
        for (const a of assessed) {
            if (!results.includes(`"title":"${a.framework} ${a.id}"`))
                found.push(`${a.id} missing from the results`);
            if (
                !soa.includes(
                    `| ${a.id} | ${a.title} | ${a.control} | ${a.applicability} | ${a.status} |`,
                )
            )
                found.push(`${a.id} missing from the statement`);
        }
        for (const id of Object.keys(m.controls))
            if (!definition.includes(`"control-id":"${id}"`))
                found.push(`${id} missing from the component definition`);
        for (const [id, c] of Object.entries(m.controls))
            for (const [p, v] of Object.entries(c.params))
                if (
                    !definition.includes(
                        `"param-id":"${p}","values":["${String(v.value)}"]`,
                    )
                )
                    found.push(`${id} ${p} not set`);
        return found;
    },
    conforming: model({
        controls: {
            ...model().controls,
            "policies-exist": {
                ...model().controls["policies-exist"],
                params: {
                    "review-months": {
                        title: "t",
                        strictest: "min",
                        by_framework: { a: 12, b: 6 },
                        value: 6,
                    },
                },
            } as Model["controls"][string],
        },
    }),
    violating: {
        input: model({
            components: {
                organization: model().components["organization"],
            } as Model["components"],
        }),
        violations: [
            "images-are-scanned missing from the component definition",
        ],
    },
});

test("the weekly record names what now applies, what to do and the facts asked", () => {
    const m = model();
    const r = readings();
    const section = weeklySection(
        {
            model: m,
            observed: withImage,
            readings: r,
            assessed: assess(m, withImage, r),
            clientSites: [],
        },
        new Set(["f F-1"]),
    );
    expect(section.markdown).toContain("- f F-2, Images: do scan the images");
    expect(section.markdown).toContain("- takes-payments: q");
    expect(section.applicable).toEqual(["f F-1", "f F-2"]);
    expect(
        weeklySection(
            {
                model: m,
                observed: none,
                readings: r,
                assessed: assess(m, none, r),
                clientSites: [],
            },
            new Set(["f F-1"]),
        ).markdown,
    ).toContain("### This now applies\n\n- none");
});

// A control that both the organization and the client sites have, split: the organization's test,
// and the client sites' own part, still pending.
const mixed = (split: boolean): Model => {
    const organizationPart: Evidence = {
        kind: "test",
        requirement: "policiesExist",
    };
    const clientPart: Evidence = {
        kind: "pending",
        planned: "attestation",
        requirement: "policiesExist",
        todo: "two-step sign-in on every client admin",
    };
    return model({
        components: {
            ...model().components,
            "client-site": {
                title: "a client site",
                scope: "client-sites",
                observed_by: { facts: "clients" },
            },
        },
        controls: {
            ...model().controls,
            "policies-exist": {
                ...model().controls["policies-exist"],
                applies: {
                    any: [
                        { component: "organization" },
                        { component: "client-site" },
                    ],
                },
                evidence: {
                    kind: "parts",
                    parts: [
                        organizationPart,
                        split
                            ? { kind: "client-sites", evidence: clientPart }
                            : clientPart,
                    ],
                },
            } as Model["controls"][string],
        },
    });
};
const withClients: Observed = {
    ...withImage,
    components: { ...withImage.components, "client-site": 1 },
};

fitness("theOrganizationNeverCountsAClientSitePart", {
    check: (m: Model) => [
        ...scopeFaults(m),
        ...assess(m, withClients, readings())
            .filter((a) => a.id === "F-1" && a.status !== "met")
            .map((a) => `organization F-1 ${a.status}`),
        ...assess(m, withClients, readings(), "client-sites")
            .filter((a) => a.id === "F-1" && a.status !== "unmet")
            .map((a) => `client sites F-1 ${a.status}`),
    ],
    conforming: mixed(true),
    violating: {
        input: mixed(false),
        violations: [
            "control policies-exist applies to the client sites and to the organization but marks no client-sites part, so the organization's count would hold the client-site part",
            "organization F-1 unmet",
        ],
    },
});

test("an item only the client sites have leaves the organization's count and is no weakening", () => {
    const m: Model = {
        ...mixed(true),
        controls: {
            ...mixed(true).controls,
            "images-are-scanned": {
                ...model().controls["images-are-scanned"],
                applies: { component: "client-site" },
            } as Model["controls"][string],
        },
    };
    const r = readings();
    const organization = assess(m, withClients, r);
    const clientSites = assess(m, withClients, r, "client-sites");
    expect(organization.find((a) => a.id === "F-2")?.status).toBe(
        "not-applicable",
    );
    expect(clientSites.find((a) => a.id === "F-2")?.status).toBe("unmet");
    const before = snapshot(model(), assess(model(), withImage, r));
    expect(
        weakenings(before, snapshot(m, organization, clientSites), m),
    ).toEqual([]);
});

fitness("theComponentsOfComplianceArePublishedFromTheModel", {
    check: (input: { model: Model; page: string | null }) => [
        ...componentsPageFaults(input.model, input.page),
        ...Object.keys(input.model.components)
            .filter(
                (name) =>
                    !componentsPage(input.model).includes(`- \`${name}\`: `),
            )
            .map((name) => `${name} is not on the generated page`),
    ],
    conforming: { model: model(), page: componentsPage(model()) },
    violating: {
        input: {
            model: model({
                components: {
                    ...model().components,
                    "client-site": {
                        title: "a client site",
                        scope: "client-sites",
                        observed_by: { facts: "clients" },
                    },
                },
            }),
            page: componentsPage(model()),
        },
        violations: [
            "architecture/compliance/components.md is not what the model gives (it lacks client-site): run mise run compliance:generate and commit it",
        ],
    },
});

test("the page places each component at its level and counts the kinds of evidence", () => {
    const page = componentsPage(model());
    expect(page).toContain(
        "## The organization\n\n- `organization`: o. Scope `organization`",
    );
    expect(page).toContain("## The platform\n\n- `container-image`: c.");
    expect(page).toContain("- `pending`: 1 control.");
    expect(page).toContain("- `test`: 1 control.");
    expect(() =>
        componentsPage(
            model({
                components: {
                    x: {
                        title: "x",
                        scope: "elsewhere",
                        observed_by: { facts: "organization" },
                    },
                },
            }),
        ),
    ).toThrow("the scope elsewhere of component x has no level");
});
