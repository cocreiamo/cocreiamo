// The page through which a person reports a concern loads no telemetry (requirement
// aReportingPageLoadsNoTelemetry). Run after the build, like the other tests of this folder.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

import { receiverOrigin } from "../faro/config.ts";

const REPORTING_PAGES = [
    "_site/whistleblowing/index.html",
    "_site/it/whistleblowing/index.html",
];

/** What in a page would send a visit to the telemetry: its script, or the receiver named in the page. */
export function telemetryIn(name: string, html: string): string[] {
    const faults: string[] = [];
    if (/<script[^>]+faro[^>]*>/i.test(html))
        faults.push(`${name}: loads the telemetry script`);
    if (html.includes(new URL(receiverOrigin).host))
        faults.push(`${name}: names the telemetry receiver`);
    return faults;
}

test("test_a_reporting_page_loads_no_telemetry", () => {
    for (const page of REPORTING_PAGES)
        assert.deepEqual(telemetryIn(page, readFileSync(page, "utf8")), []);
});

test("test_a_reporting_page_loads_no_telemetry_detects_violation", () => {
    const page = readFileSync(REPORTING_PAGES[0] ?? "", "utf8").replace(
        "</body>",
        '<script src="/assets/js/faro.js" defer></script></body>',
    );
    assert.deepEqual(telemetryIn("whistleblowing", page), [
        "whistleblowing: loads the telemetry script",
    ]);
});
