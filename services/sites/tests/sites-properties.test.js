import fc from "fast-check";
import { describe, expect, test } from "vitest";

import { isVersion, parsePointer } from "../src/layout.js";
import { resolve } from "../src/serve.js";

// What a request path is built from: random text and the fragments a path must be refused or confined for,
// each written plainly or percent-encoded.
const FRAGMENTS = ["..", ".", "%2e%2e", "_site.json", "_pagefind", ".env", ".well-known", "%00", "%5c", "\\", "%2F", "a", "index.html"];
const fragment = fc.oneof(fc.string(), fc.constantFrom(...FRAGMENTS), fc.string().map(encodeURIComponent));
const pathnames = fc.array(fragment, { maxLength: 8 }).map((parts) => `/${parts.join("/")}`);

/** The faults of what a path resolved to, read from the answer alone. @param {string} pathname @param {ReturnType<typeof resolve>} answer */
function pathFaults(pathname, answer) {
    if (answer === null) return [];
    if ("redirect" in answer) {
        return answer.redirect.startsWith("/") && !answer.redirect.startsWith("//") ? [] : [`${pathname}: the redirect leaves the site`];
    }
    const segments = answer.file.split("/");
    const faults = [];
    if (answer.file.startsWith("/")) faults.push("the file starts with a slash");
    if (/[\0\\]/.test(answer.file)) faults.push("the file holds a NUL or a backslash");
    if (segments.some((s) => s === "." || s === "..")) faults.push("the file climbs");
    if (segments.some((s, at) => s.startsWith(".") && !(at === 0 && s === ".well-known"))) faults.push("the file is hidden");
    if (segments.some((s) => s.startsWith("_") && s !== "_pagefind")) faults.push("the file is a build file");
    return faults.map((fault) => `${pathname}: ${fault}`);
}

/** @param {(pathname: string) => ReturnType<typeof resolve>} resolver */
const confines = (resolver) =>
    fc.check(
        fc.property(pathnames, (pathname) => pathFaults(pathname, resolver(pathname)).length === 0),
        { numRuns: 500 },
    );

/** @param {(text: string) => { version: unknown, headers?: Record<string, string> } | null} reader */
const readsOnlyWhatIsSafe = (reader) => {
    const texts = fc.oneof(
        fc.string(),
        fc.jsonValue().map((value) => JSON.stringify(value)),
        fc.string().map((text) => JSON.stringify({ version: text, headers: { "X-A": text } })),
    );
    return fc.check(
        fc.property(texts, (text) => {
            const pointer = reader(text);
            return (
                pointer === null ||
                (isVersion(pointer.version) && Object.values(pointer.headers ?? {}).every((value) => !/[\r\n]/.test(value)))
            );
        }),
        { numRuns: 500 },
    );
};

describe("any text a visitor or a bucket gives", () => {
    test("test_request_path_resolved_or_refused_for_any_text", () => {
        const result = confines(resolve);
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_request_path_resolved_or_refused_for_any_text_detects_violation", () => {
        // A resolver that refuses only a literal climb.
        /** @param {string} pathname */
        const careless = (pathname) => (pathname.includes("..") ? null : { file: decodeURIComponent(pathname).slice(1) });
        expect(confines(careless).failed).toBe(true);
    });

    test("test_damaged_pointer_is_unpublished_site_for_any_text", () => {
        const result = readsOnlyWhatIsSafe(parsePointer);
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_damaged_pointer_is_unpublished_site_for_any_text_detects_violation", () => {
        // A reader that trusts the version the pointer names, whatever it names.
        /** @param {string} text */
        const trusting = (text) => {
            try {
                return { version: JSON.parse(text).version };
            } catch {
                return null;
            }
        };
        expect(readsOnlyWhatIsSafe(trusting).failed).toBe(true);
    });
});
