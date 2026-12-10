// The Link headers that announce, for each page of a built site, the assets
// the page cannot render without: its stylesheets and the fonts those
// stylesheets declare. They are read from the build output at publication,
// never listed by hand; the Worker sends them with the page, and the edge
// replays them as Early Hints (103) on the next request.

import { Parser } from "htmlparser2";

import type { SiteFile } from "./types.ts";

/** A page's Link value, by the path of the page inside the site. */
export type Links = Record<string, string>;

const ELSEWHERE = /^\s*(?:[a-z][a-z0-9+.-]*:)?\/\//i;
const FONT_FACE = /@font-face\s*\{[^}]*\}/gi;
const URL = /url\(\s*(['"]?)([^'")]+)\1\s*\)/gi;
// A Link header longer than this is dropped by some proxies; the assets past it are left out.
export const MAX_LINK = 2048;

const text = async (file: SiteFile): Promise<string> => {
    const body = await file.read();
    return typeof body === "string" ? body : new TextDecoder().decode(body);
};

// The path inside the site that a reference from `from` names, or null when it
// names another host, data, or something outside the site.
export function target(from: string, reference: string): string | null {
    if (ELSEWHERE.test(reference) || /^[a-z][a-z0-9+.-]*:/i.test(reference.trim())) return null;
    const clean = reference.trim().split(/[?#]/)[0] ?? "";
    if (!clean) return null;
    const base = clean.startsWith("/") ? [] : from.split("/").slice(0, -1);
    for (const part of clean.split("/")) {
        if (part === "" || part === ".") continue;
        if (part === "..") {
            if (!base.length) return null;
            base.pop();
        } else base.push(part);
    }
    return base.join("/");
}

/** The stylesheets a page links, as paths inside the site, in the order of the page. */
export function stylesheets(path: string, html: string): string[] {
    const found: string[] = [];
    const parser = new Parser({
        onopentag(tag, attributes) {
            const rel = (attributes.rel ?? "").toLowerCase().split(/\s+/);
            if (tag !== "link" || attributes.href === undefined || !rel.includes("stylesheet")) return;
            const file = target(path, attributes.href);
            if (file !== null && !found.includes(file)) found.push(file);
        },
    });
    parser.write(html);
    parser.end();
    return found;
}

/** The woff2 fonts a stylesheet declares with @font-face, as paths inside the site. */
export function fonts(path: string, css: string): string[] {
    const found: string[] = [];
    for (const face of css.match(FONT_FACE) ?? []) {
        for (const [, , reference] of face.matchAll(URL)) {
            const file = reference && /\.woff2$/i.test(reference.split(/[?#]/)[0] ?? "") ? target(path, reference) : null;
            if (file !== null && !found.includes(file)) found.push(file);
        }
    }
    return found;
}

const entry = (file: string): string =>
    file.endsWith(".css") ? `</${file}>; rel=preload; as=style` : `</${file}>; rel=preload; as=font; type="font/woff2"; crossorigin`;

/** The Link value of every page of the site that has critical assets the site holds. */
export async function links(files: SiteFile[]): Promise<Links> {
    const byPath = new Map(files.map((file) => [file.path, file]));
    const fontsOf = new Map<string, string[]>();
    const out: Links = {};
    for (const file of files) {
        if (!file.path.endsWith(".html")) continue;
        const assets: string[] = [];
        for (const sheet of stylesheets(file.path, await text(file))) {
            const css = byPath.get(sheet);
            if (!css) continue;
            if (!fontsOf.has(sheet))
                fontsOf.set(
                    sheet,
                    fonts(sheet, await text(css)).filter((font) => byPath.has(font)),
                );
            assets.push(sheet, ...(fontsOf.get(sheet) ?? []));
        }
        let value = "";
        for (const asset of new Set(assets)) {
            const next = value ? `${value}, ${entry(asset)}` : entry(asset);
            if (next.length > MAX_LINK) break;
            value = next;
        }
        if (value) out[file.path] = value;
    }
    return out;
}

// The links as the Worker trusts them: page paths to one-line values, nothing else.
export function cleanLinks(value: unknown): Links {
    if (value === undefined || value === null) return {};
    if (typeof value !== "object" || Array.isArray(value)) throw new Error("links must be an object of page and value");
    for (const [page, link] of Object.entries(value)) {
        if (typeof link !== "string" || /[\r\n]/.test(link) || /[\r\n]/.test(page))
            throw new Error(`the link of ${page} must be one line of text`);
    }
    return { ...value } as Links;
}
