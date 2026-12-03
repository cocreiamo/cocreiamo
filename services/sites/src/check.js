// What every site must hold before it is published, checked on its built
// folder (the requirements are the package SiteStandards of the model).

import { Parser } from "htmlparser2";

import { cleanHeaders } from "./layout.js";

const POLICY = "Content-Security-Policy";

// The attributes through which a page loads something by itself. A link a
// person follows (`a href`) loads nothing.
const LOADERS = [
    ["script", "src"],
    ["img", "src"],
    ["img", "srcset"],
    ["source", "src"],
    ["source", "srcset"],
    ["iframe", "src"],
    ["video", "src"],
    ["video", "poster"],
    ["audio", "src"],
    ["embed", "src"],
    ["object", "data"],
    ["track", "src"],
];
const LINKS = new Set([
    "stylesheet",
    "preload",
    "modulepreload",
    "prefetch",
    "preconnect",
    "dns-prefetch",
    "icon",
    "manifest",
    "apple-touch-icon",
]);
const ELSEWHERE = /^\s*(?:[a-z][a-z0-9+.-]*:)?\/\//i;

/** @param {string} value */
const elsewhere = (value) => value.split(",").some((part) => ELSEWHERE.test(part));

/** @param {unknown} headers @returns {string[]} */
export function policyFaults(headers) {
    /** @type {Record<string, string>} */
    let clean;
    try {
        clean = cleanHeaders(headers);
    } catch (error) {
        return [error instanceof Error ? error.message : String(error)];
    }
    const policy = Object.entries(clean).find(([name]) => name.toLowerCase() === POLICY.toLowerCase())?.[1];
    if (!policy?.trim()) return [`the site declares no ${POLICY}`];
    const directives = Object.fromEntries(
        policy
            .split(";")
            .map((directive) => directive.trim().split(/\s+/))
            .filter(([name]) => name)
            .map(([name, ...sources]) => [name, sources]),
    );
    if (!directives["default-src"]) return [`the ${POLICY} has no default-src`];
    return [];
}

/** @param {string} path @param {string} html @returns {string[]} */
export function pageFaults(path, html) {
    /** @type {string[]} */
    const faults = [];
    const parser = new Parser({
        // The parser gives the names of tags and attributes in lower case.
        onopentag(tag, attributes) {
            for (const [loader, attribute] of LOADERS) {
                const value = attributes[attribute];
                if (tag === loader && value !== undefined && elsewhere(value)) {
                    faults.push(`${path}: <${tag} ${attribute}> loads from another host: ${value}`);
                }
            }
            if (tag === "link" && attributes.href !== undefined) {
                const rel = (attributes.rel ?? "").toLowerCase().split(/\s+/);
                if (rel.some((kind) => LINKS.has(kind)) && elsewhere(attributes.href)) {
                    faults.push(`${path}: <link rel="${rel.join(" ")}"> loads from another host: ${attributes.href}`);
                }
            }
        },
    });
    parser.write(html);
    parser.end();
    return faults;
}

// check: every fault of a built site; none means it may be published.
/** @param {{ files: import("./types").SiteFile[], headers: unknown }} site */
export async function check({ files, headers }) {
    const faults = policyFaults(headers);
    if (!files.some((file) => file.path === "index.html")) faults.push("the site has no index.html");
    for (const file of files) {
        if (!file.path.endsWith(".html")) continue;
        const body = await file.read();
        faults.push(...pageFaults(file.path, typeof body === "string" ? body : new TextDecoder().decode(body)));
    }
    return faults;
}
