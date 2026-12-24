// A reporting page, marked by its referrer policy, loads no vitals (requirement aReportingPageLoadsNoVitals).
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

/** What in a page would send a visit to the vitals: its script, or the receiver named in the page. */
export function vitalsIn(name: string, html: string): string[] {
    const faults: string[] = [];
    if (/<script[^>]+vitals[^>]*>/i.test(html))
        faults.push(`${name}: loads the vitals script`);
    // Counted, not looked for as a part of an address: the text of a page is searched here, and no address is judged.
    if (html.split("vitals.cocreiamo.com").length > 1)
        faults.push(`${name}: names the vitals receiver`);
    return faults;
}

test("the built whistleblowing pages are reporting pages and load no vitals", () => {
    const reporting = pages("_site").filter((page) =>
        REPORTING.test(readFileSync(page, "utf8")),
    );
    assert.deepEqual(reporting.toSorted(), [
        "_site/it/whistleblowing/index.html",
        "_site/whistleblowing/index.html",
    ]);
    for (const page of reporting)
        assert.deepEqual(vitalsIn(page, readFileSync(page, "utf8")), []);
});

test("a built reporting page with the vitals script is caught", () => {
    const page = readFileSync(
        "_site/whistleblowing/index.html",
        "utf8",
    ).replace(
        "</head>",
        '<script src="/vitals.js" defer></script></head>',
    );
    assert.deepEqual(vitalsIn("whistleblowing", page), [
        "whistleblowing: loads the vitals script",
    ]);
});
