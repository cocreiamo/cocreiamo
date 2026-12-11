// The archive of a site is rebuilt from its files alone: the same files with other times, written in
// another order, give the same bytes. The companion feeds the check an archiver that keeps the times.
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, utimesSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { after, test } from "node:test";

import { create } from "tar";

import { archive, entriesOf } from "../../src/archive.ts";

const work = mkdtempSync(join(tmpdir(), "site-archive-"));
after(() => rmSync(work, { recursive: true, force: true }));

const PAGES: Record<string, string> = {
    "index.html": "home",
    "about/index.html": "about",
    "assets/site.css": "body{}",
    "assets/a/b.js": "1",
};

/** The pages in a folder of their own, written in the order given, every file and folder at the time given. */
function built(name: string, order: string[], seconds: number): string {
    const folder = join(work, name);
    for (const path of order) {
        mkdirSync(join(folder, dirname(path)), { recursive: true });
        writeFileSync(join(folder, path), PAGES[path] ?? "");
    }
    for (const path of entriesOf(folder)) utimesSync(join(folder, path), seconds, seconds);
    return folder;
}

type Archiver = (folder: string, file: string) => Promise<void>;

/** What differs between the archives of the same files written twice, at other times and in another order. */
async function reproducibilityFaults(archiver: Archiver, name: string): Promise<string[]> {
    const paths = Object.keys(PAGES);
    const first = built(`${name}-first`, paths, 1_000_000_000);
    const second = built(`${name}-second`, paths.toReversed(), 1_700_000_000);
    const digests = await Promise.all(
        [first, second].map(async (folder) => {
            const file = `${folder}.tar`;
            await archiver(folder, file);
            return createHash("sha256").update(readFileSync(file)).digest("hex");
        }),
    );
    return digests[0] === digests[1] ? [] : [`the digest of the archive changed with the times or the order of the files: ${digests.join(" != ")}`];
}

test("test_archive_of_a_site_is_reproducible", async () => {
    assert.deepEqual(await reproducibilityFaults(archive, "ours"), []);
    assert.deepEqual(entriesOf(built("listed", Object.keys(PAGES), 0)), [
        "about",
        "about/index.html",
        "assets",
        "assets/a",
        "assets/a/b.js",
        "assets/site.css",
        "index.html",
    ]);
});

test("test_archive_of_a_site_is_reproducible_detects_violation", async () => {
    const keepsTimes: Archiver = (folder, file) => create({ file, cwd: folder }, ["."]);
    const faults = await reproducibilityFaults(keepsTimes, "naive");
    assert.equal(faults.length, 1);
    assert.match(faults[0] ?? "", /digest of the archive changed/);
});
