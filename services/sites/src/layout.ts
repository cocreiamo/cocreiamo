// How a site lies in its bucket, shared by the Worker that serves it and by
// the command that publishes it:
//
//   current.json                 which version is live, and its headers
//   versions/<version>/...       the files of one version
//   versions/<version>/_site.json  the headers of that version

import type { Headers, Pointer } from "./types.ts";

export const CURRENT = "current.json";
export const VERSIONS = "versions/";
export const MANIFEST = "_site.json";

const VERSION = /^[0-9A-Za-z][0-9A-Za-z._-]{0,63}$/;
const HEADER = /^[A-Za-z][A-Za-z0-9-]*$/;

export function isVersion(text: unknown): text is string {
    return typeof text === "string" && VERSION.test(text) && !text.includes("..");
}

export function folderOf(version: string): string {
    return `${VERSIONS}${version}`;
}

// The headers a site may add: names and one-line values, nothing else.
export function cleanHeaders(headers: unknown): Headers {
    if (headers === undefined || headers === null) return {};
    if (typeof headers !== "object" || Array.isArray(headers)) throw new Error("headers must be an object of name and value");
    for (const [name, value] of Object.entries(headers)) {
        if (!HEADER.test(name)) throw new Error(`not a header name: ${name}`);
        if (typeof value !== "string" || /[\r\n]/.test(value)) throw new Error(`the value of ${name} must be one line of text`);
    }
    return { ...headers } as Headers;
}

// The pointer as the Worker trusts it: null when it cannot be read, so that
// a damaged pointer shows as a site not published and never as another site.
export function parsePointer(text: string): Pointer | null {
    try {
        const pointer = JSON.parse(text) as { version?: unknown; headers?: unknown };
        if (!isVersion(pointer.version)) return null;
        return { version: pointer.version, headers: cleanHeaders(pointer.headers) };
    } catch {
        return null;
    }
}

// A preview of a pull request lies in the preview bucket of its site under pr-<number>/, in the same layout as
// a live site: the code that publishes and serves a site works there unchanged, on a store and a folder that
// carry the prefix.
const PREVIEW_LABEL = /^pr-([1-9][0-9]{0,8})$/;

// Splits a name asked into the number of a pull request and the name of the preview host that follows it
// (pr-12.preview.example.com), or null.
export function previewName(hostname: string): { number: string; host: string } | null {
    const dot = hostname.indexOf(".");
    const match = dot > 0 ? PREVIEW_LABEL.exec(hostname.slice(0, dot)) : null;
    return match?.[1] === undefined ? null : { number: match[1], host: hostname.slice(dot + 1) };
}

export function previewPrefix(number: string): string {
    return `pr-${number}/`;
}

// The moment a version was published, from its name, or null for a name that does not tell.
export function publishedAt(version: string): number | null {
    const match = /^(\d{4}-\d{2}-\d{2})T(\d{2})-(\d{2})-(\d{2})Z$/.exec(version);
    const time = match ? Date.parse(`${match[1]}T${match[2]}:${match[3]}:${match[4]}Z`) : NaN;
    return Number.isNaN(time) ? null : time;
}
