// What every site must hold before it is published, checked on its built
// folder (the requirements are the package SiteStandards of the model).

import { Parser } from "htmlparser2";

import { cleanHeaders } from "./layout.ts";
import type { SiteFile } from "./types.ts";

const POLICY = "Content-Security-Policy";

// The attributes through which a page loads something by itself. A link a
// person follows (`a href`) loads nothing.
const LOADERS: [string, string][] = [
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

const elsewhere = (value: string): boolean => value.split(",").some((part) => ELSEWHERE.test(part));

export function policyFaults(headers: unknown): string[] {
    let clean: Record<string, string>;
    try {
        clean = cleanHeaders(headers);
    } catch (error) {
        return [error instanceof Error ? error.message : String(error)];
    }
    const policy = Object.entries(clean).find(([name]) => name.toLowerCase() === POLICY.toLowerCase())?.[1];
    if (!policy?.trim()) return [`the site declares no ${POLICY}`];
    const directives = new Set(
        policy
            .split(";")
            .map((directive) => directive.trim().split(/\s+/)[0])
            .filter((name) => name),
    );
    if (!directives.has("default-src")) return [`the ${POLICY} has no default-src`];
    return [];
}

export function pageFaults(path: string, html: string): string[] {
    const faults: string[] = [];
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

/** The hosts a script or a style names in absolute URLs; in a style, only where it loads something, not in a comment. */
export function hostsIn(text: string, path = ""): string[] {
    const read = path.endsWith(".css") ? [...text.matchAll(CSS_LOADS)].map((found) => found[1] ?? found[2]).join("\n") : text;
    return [...read.matchAll(URL_HOST)].map((found) => (found[1] ?? "").toLowerCase().replace(/\.$/, ""));
}

/** The hosts a Content-Security-Policy allows: its sources that are not keywords or schemes. */
export function policyHosts(headers: unknown): string[] {
    let clean: Record<string, string>;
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
 */
export function declaredHosts(declared: unknown): { declared: Set<string>; faults: string[] } {
    const faults: string[] = [];
    const list: unknown = declared && typeof declared === "object" && "hosts" in declared ? declared.hosts : [];
    if (!Array.isArray(list)) return { declared: new Set(), faults: ["the declaration of hosts has no list `hosts`"] };
    const names = new Set<string>();
    for (const entry of list as ({ host?: unknown; reason?: unknown } | null | undefined)[]) {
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
 */
export function hostFaults({
    files,
    headers,
    hosts,
}: {
    files: { path: string; text: string }[];
    headers: unknown;
    hosts?: unknown;
}): string[] {
    const { declared, faults } = declaredHosts(hosts);
    const named: [string, string][] = policyHosts(headers).map((host) => ["the Content-Security-Policy", host]);
    for (const file of files)
        if (/\.(?:m?js|css)$/.test(file.path)) for (const host of hostsIn(file.text, file.path)) named.push([file.path, host]);
    for (const [where, host] of named) {
        if (!declared.has(host)) faults.push(`${where} names the host ${host}, which the site does not declare with a reason`);
    }
    return faults;
}

// check: every fault of a built site; none means it may be published.
export async function check({ files, headers, hosts }: { files: SiteFile[]; headers: unknown; hosts?: unknown }): Promise<string[]> {
    const faults = policyFaults(headers);
    const code: { path: string; text: string }[] = [];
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
