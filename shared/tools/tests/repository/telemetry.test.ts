// The browser telemetry of a site and its reporting pages (requirements
// browserTelemetrySendsOnlyAllowedMetadata and aReportingPageLoadsNoTelemetry). The built site is checked
// again by the tests of www/ after its build.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import { declaredText, type TextFile } from "../../src/lib/tracked-text.ts";
import {
    allowed,
    buildConfig,
    type FaroItem,
} from "../../../../www/faro/config.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const visitor = "the visitor typed a private sentence here";

/** What the instrumentation may hand over: each kind of item, with free text where a visitor's text can land. */
const SAMPLES: readonly FaroItem[] = [
    {
        type: "exception",
        payload: {
            type: "TypeError",
            value: `Cannot read ${visitor}`,
            timestamp: "2026-12-10T10:00:00.000Z",
            context: { note: visitor },
            stacktrace: {
                frames: [
                    {
                        filename: "https://cocreiamo.com/assets/js/faro.js?v=1",
                        function: "send",
                        lineno: 3,
                        colno: 9,
                    },
                ],
            },
            trace: {
                trace_id: "11112222333344445555666677778888",
                span_id: "1111222233334444",
            },
        },
        meta: {
            page: { url: "https://cocreiamo.com/it/?q=private%20words#x" },
            browser: {
                name: "Firefox",
                userAgent: "Mozilla/5.0 (X11; Linux)",
                language: "it",
            },
            user: { email: "someone@example.com" },
            session: { id: "abc123", attributes: { note: visitor } },
        },
    },
    { type: "log", payload: { level: "log", message: visitor }, meta: {} },
    {
        type: "event",
        payload: {
            name: "faro.performance.navigation",
            attributes: {
                name: "https://cocreiamo.com/it/?utm=secret#frag",
                duration: "120",
                note: visitor,
            },
        },
        meta: {},
    },
    {
        type: "measurement",
        payload: { type: "web-vitals", values: { lcp: 1200, note: visitor } },
        meta: {},
    },
    {
        type: "trace",
        payload: {
            resourceSpans: [
                {
                    scopeSpans: [
                        {
                            spans: [
                                {
                                    name: "documentFetch",
                                    attributes: [
                                        {
                                            key: "http.url",
                                            value: {
                                                stringValue:
                                                    "https://cocreiamo.com/api?token=1",
                                            },
                                        },
                                        {
                                            key: "note",
                                            value: { stringValue: visitor },
                                        },
                                    ],
                                },
                            ],
                        },
                    ],
                },
            ],
        },
        meta: {},
    },
];

/** Every string that leaves the browser and could be what someone typed: words with spaces, a query, an address. */
function freeText(node: unknown, at = "item"): string[] {
    if (typeof node === "string")
        return /\s|[?#@]/.test(node) ? [`${at}: free text`] : [];
    if (Array.isArray(node))
        return node.flatMap((child, i) =>
            freeText(child, `${at}[${String(i)}]`),
        );
    if (node !== null && typeof node === "object")
        return Object.entries(node).flatMap(([name, child]) =>
            freeText(child, `${at}.${name}`),
        );
    return [];
}

const sent = (send: (item: FaroItem) => FaroItem | null) =>
    SAMPLES.flatMap((item) => {
        const out = send(item);
        return out === null ? [] : freeText(out, item.type);
    });

// A filter that only cuts the query of URLs, as the telemetry did before the allowlist.
const filterOnly = (item: FaroItem): FaroItem =>
    JSON.parse(JSON.stringify(item).replace(/\?[^"#]*/g, "")) as FaroItem;

fitness("browserTelemetrySendsOnlyAllowedMetadata", {
    check: sent,
    conforming: buildConfig({ app: "www", version: "0.0.1" }).beforeSend,
    violating: {
        input: filterOnly,
        violations: [
            "exception.payload.value",
            "exception.payload.context.note",
            "exception.meta.page.url",
            "exception.meta.browser.userAgent",
            "exception.meta.user.email",
            "exception.meta.session.attributes.note",
            "log.payload.message",
            "event.payload.attributes.name",
            "event.payload.attributes.note",
            "measurement.payload.values.note",
            "trace.payload.resourceSpans[0].scopeSpans[0].spans[0].attributes[1].value.stringValue",
        ].map((at) => `${at}: free text`),
    },
});

test("what the allowlist keeps of an error and of a console line", () => {
    const [exception, log] = SAMPLES.map((item) => allowed(item));
    expect(log).toBeNull();
    expect(exception?.meta).toEqual({
        page: { url: "/it/" },
        browser: { name: "Firefox" },
        session: { id: "abc123" },
    });
    expect(exception?.payload).toMatchObject({ value: "TypeError" });
    expect(allowed({ type: "unknown", payload: {}, meta: {} })).toBeNull();
});

// ---- aReportingPageLoadsNoTelemetry ------------------------------------------------------------

interface Site {
    /** The source pages of the site. */
    readonly pages: readonly TextFile[];
    /** The layout that loads the telemetry script. */
    readonly layout: TextFile;
}

/** A page is a reporting page by what it is about; it must say so, and the layout must honour it. */
const ABOUT_REPORTING = /whistleblowing|segnalazion/i;

function reportingFaults({ pages, layout }: Site): string[] {
    const faults = pages
        .filter((page) => ABOUT_REPORTING.test(page.name))
        .filter(
            (page) =>
                !/^---\n[\s\S]*?^reporting: true$[\s\S]*?^---$/m.test(
                    page.text,
                ),
        )
        .map(
            (page) =>
                `${page.name}: a reporting page that does not declare reporting: true`,
        );
    for (const line of layout.text.split("\n"))
        if (
            line.includes("faro.js") &&
            !/\{% if [^%]*\bnot reporting\b[^%]*%\}/.test(line)
        )
            faults.push(
                `${layout.name}: loads the telemetry script without excluding reporting pages`,
            );
    return faults;
}

const layoutName = "www/src/_includes/base.njk";

fitness("aReportingPageLoadsNoTelemetry", {
    check: reportingFaults,
    conforming: {
        pages: declaredText(MONOREPO, ["www/src/**"]).filter((page) =>
            /\.(md|njk)$/.test(page.name),
        ),
        layout: {
            name: layoutName,
            text: readFileSync(join(MONOREPO, layoutName), "utf8"),
        },
    },
    violating: {
        input: {
            pages: [
                {
                    name: "www/src/whistleblowing.md",
                    text: "---\nlayout: page.njk\n---\n\nReport here.\n",
                },
            ],
            layout: {
                name: layoutName,
                text: '{% if telemetry %}<script src="/assets/js/faro.js" defer></script>{% endif %}\n',
            },
        },
        violations: [
            "www/src/whistleblowing.md: a reporting page that does not declare reporting: true",
            `${layoutName}: loads the telemetry script without excluding reporting pages`,
        ],
    },
});
