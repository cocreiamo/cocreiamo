// How a site lies in its bucket, shared by the Worker that serves it and by
// the command that publishes it:
//
//   current.json                 which version is live, its headers and links
//   versions/<version>/...       the files of one version
//   versions/<version>/_site.json  the headers and the page links of that version

import { cleanLinks } from "./hints.ts";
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
        const pointer = JSON.parse(text) as { version?: unknown; headers?: unknown; links?: unknown };
        if (!isVersion(pointer.version)) return null;
        return { version: pointer.version, headers: cleanHeaders(pointer.headers), links: cleanLinks(pointer.links) };
    } catch {
        return null;
    }
}
