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

const URL_HOST = /\b(?:https?|wss?):\/\/([a-z0-9.-]+)/gi;

const CSS_LOADS = /url\(\s*['"]?([^'")\s]+)|@import\s+['"]([^'"]+)/gi;

/** The hosts a script or a style names in absolute URLs; in a style, only where it loads something, not in a comment. @param {string} text @param {string} path @returns {string[]} */
export function hostsIn(text, path = "") {
    const read = path.endsWith(".css") ? [...text.matchAll(CSS_LOADS)].map((found) => found[1] ?? found[2]).join("\n") : text;
    return [...read.matchAll(URL_HOST)].map((found) => found[1].toLowerCase().replace(/\.$/, ""));
}

/** The hosts a Content-Security-Policy allows: its sources that are not keywords or schemes. @param {unknown} headers @returns {string[]} */
export function policyHosts(headers) {
    /** @type {Record<string, string>} */
    let clean;
    try {
        clean = cleanHeaders(headers);
    } catch {
        return [];
    }
    const policy = Object.entries(clean).find(([name]) => name.toLowerCase() === POLICY.toLowerCase())?.[1] ?? "";
    return policy
        .split(";")
        .flatMap((directive) => directive.trim().split(/\s+/).slice(1))
        .filter((source) => source && !source.startsWith("'") && !source.endsWith(":"))
        .map((source) =>
            source
                .replace(/^[a-z][a-z0-9+.-]*:\/\//i, "")
                .replace(/[/:?#].*$/, "")
                .toLowerCase(),
        );
}

/**
 * The declaration of the hosts a site may name is `{ "hosts": [{ "host", "reason" }] }`: a host without a reason of at
 * least three words is not declared.
 * @param {unknown} declared @returns {{ declared: Set<string>, faults: string[] }}
 */
export function declaredHosts(declared) {
    /** @type {string[]} */
    const faults = [];
    const list = declared && typeof declared === "object" && "hosts" in declared ? declared.hosts : [];
    if (!Array.isArray(list)) return { declared: new Set(), faults: ["the declaration of hosts has no list `hosts`"] };
    const names = new Set();
    for (const entry of list) {
        const host = typeof entry?.host === "string" ? entry.host.trim().toLowerCase() : "";
        const reason = typeof entry?.reason === "string" ? entry.reason.trim() : "";
        if (!host || host.includes("*") || /[/:\s]/.test(host))
            faults.push(`the declaration names a host that is not a plain host name: ${JSON.stringify(entry?.host)}`);
        else if (reason.split(/\s+/).filter(Boolean).length < 3)
            faults.push(`the declared host ${host} has no reason of at least three words`);
        else names.add(host);
    }
    return { declared: names, faults };
}

/**
 * Every host that the policy or the code of a site (scripts and styles) names must be declared with its reason.
 * @param {{ files: { path: string, text: string }[], headers: unknown, hosts?: unknown }} site @returns {string[]}
 */
export function hostFaults({ files, headers, hosts }) {
    const { declared, faults } = declaredHosts(hosts);
    /** @type {[string, string][]} */
    const named = policyHosts(headers).map((host) => ["the Content-Security-Policy", host]);
    for (const file of files)
        if (/\.(?:m?js|css)$/.test(file.path)) for (const host of hostsIn(file.text, file.path)) named.push([file.path, host]);
    for (const [where, host] of named) {
        if (!declared.has(host)) faults.push(`${where} names the host ${host}, which the site does not declare with a reason`);
    }
    return faults;
}

// check: every fault of a built site; none means it may be published.
/** @param {{ files: import("./types").SiteFile[], headers: unknown, hosts?: unknown }} site */
export async function check({ files, headers, hosts }) {
    const faults = policyFaults(headers);
    /** @type {{ path: string, text: string }[]} */
    const code = [];
    for (const file of files) {
        if (!/\.(?:m?js|css)$/.test(file.path)) continue;
        const body = await file.read();
        code.push({ path: file.path, text: typeof body === "string" ? body : new TextDecoder().decode(body) });
    }
    faults.push(...hostFaults({ files: code, headers, hosts }));
    if (!files.some((file) => file.path === "index.html")) faults.push("the site has no index.html");
    for (const file of files) {
        if (!file.path.endsWith(".html")) continue;
        const body = await file.read();
        faults.push(...pageFaults(file.path, typeof body === "string" ? body : new TextDecoder().decode(body)));
    }
    return faults;
}
