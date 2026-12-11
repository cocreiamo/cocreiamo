import { describe, expect, test } from "vitest";
import { WriteEntry, create, entries } from "tar/core";

import { archiveOf } from "../src/archive.ts";
import type { SiteFile } from "../src/types.ts";

const PAGES: Record<string, string> = {
    "index.html": "home",
    "about/index.html": "about",
    "assets/site.css": "body{}",
    "assets/a/b.js": "1",
};

const filesOf = (paths: string[]): SiteFile[] => paths.map((path) => ({ path, read: async () => PAGES[path] ?? "" }));

type Archiver = (files: SiteFile[]) => Promise<ReadableStream<Uint8Array>>;

const digestOf = async (stream: ReadableStream<Uint8Array>) =>
    [...new Uint8Array(await crypto.subtle.digest("SHA-256", await new Response(stream).arrayBuffer()))]
        .map((byte) => byte.toString(16).padStart(2, "0"))
        .join("");

/** What differs between two archives of the same files, given in another order and made at another moment. */
async function reproducibilityFaults(archiver: Archiver): Promise<string[]> {
    const paths = Object.keys(PAGES);
    const first = await digestOf(await archiver(filesOf(paths)));
    await new Promise((done) => setTimeout(done, 1100));
    const second = await digestOf(await archiver(filesOf(paths.toReversed())));
    return first === second ? [] : [`the digest of the archive changed with the order of the files or the moment: ${first} != ${second}`];
}

describe("archiveOfASiteIsReproducible", () => {
    test("test_archive_of_a_site_is_reproducible", async () => {
        expect(await reproducibilityFaults(archiveOf)).toEqual([]);
        const listed: string[] = [];
        for await (const entry of entries(await archiveOf(filesOf(Object.keys(PAGES))))) {
            listed.push(`${entry.path} ${entry.type} ${entry.mtime?.getTime() ?? "none"} ${entry.uid ?? 0}`);
            if (entry.type === "File") expect(await entry.text()).toBe(PAGES[entry.path]);
        }
        expect(listed.map((listedEntry) => listedEntry.split(" ")[0])).toEqual([
            "about/",
            "about/index.html",
            "assets/",
            "assets/a/",
            "assets/a/b.js",
            "assets/site.css",
            "index.html",
        ]);
        for (const entry of listed.filter((listedEntry) => listedEntry.includes(" File "))) expect(entry).toMatch(/ File 0 0$/);
    });

    test("test_archive_of_a_site_is_reproducible_detects_violation", async () => {
        const keepsTheMoment: Archiver = async (files) =>
            create(
                {},
                await Promise.all(
                    files.map(async (file) => new WriteEntry({ path: file.path, mtime: new Date() }, String(await file.read()))),
                ),
            );
        const faults = await reproducibilityFaults(keepsTheMoment);
        expect(faults).toHaveLength(1);
        expect(faults[0]).toMatch(/digest of the archive changed/);
    });
});
