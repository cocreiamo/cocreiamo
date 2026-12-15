// A reporting page, marked by its referrer policy, loads no telemetry (requirement aReportingPageLoadsNoTelemetry).
import assert from "node:assert/strict";
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import test from "node:test";

const REPORTING = /<meta name="referrer" content="no-referrer"/;

function pages(dir: string): string[] {
    return readdirSync(dir).flatMap((name) => {
        const path = join(dir, name);
        if (statSync(path).isDirectory()) return pages(path);
        return path.endsWith(".html") ? [path] : [];
    });
}

/** What in a page would send a visit to the telemetry: its script, or the receiver named in the page. */
export function telemetryIn(name: string, html: string): string[] {
    const faults: string[] = [];
    if (/<script[^>]+faro[^>]*>/i.test(html))
        faults.push(`${name}: loads the telemetry script`);
    if (html.includes("faro.cocreiamo.com"))
        faults.push(`${name}: names the telemetry receiver`);
    return faults;
}

test("the built whistleblowing pages are reporting pages and load no telemetry", () => {
    const reporting = pages("_site").filter((page) =>
        REPORTING.test(readFileSync(page, "utf8")),
    );
    assert.deepEqual(reporting.toSorted(), [
        "_site/it/whistleblowing/index.html",
        "_site/whistleblowing/index.html",
    ]);
    for (const page of reporting)
        assert.deepEqual(telemetryIn(page, readFileSync(page, "utf8")), []);
});

test("a built reporting page with the telemetry script is caught", () => {
    const page = readFileSync(
        "_site/whistleblowing/index.html",
        "utf8",
    ).replace(
        "</head>",
        '<script src="/faro.js" defer></script></head>',
    );
    assert.deepEqual(telemetryIn("whistleblowing", page), [
        "whistleblowing: loads the telemetry script",
    ]);
});
