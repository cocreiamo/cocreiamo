// The command writes the archive of a folder: the same files at other times, written in another
// order, give the same bytes. What the archive holds is the requirement of tests/archive.test.ts.
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, utimesSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { after, test } from "node:test";
import { fileURLToPath } from "node:url";

import { spawnSync } from "../../../../shared/core/src/process.ts";

const SITE = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "bin", "site.ts");
const work = mkdtempSync(join(tmpdir(), "site-archive-"));
after(() => rmSync(work, { recursive: true, force: true }));

const PAGES: Record<string, string> = { "index.html": "home", "about/index.html": "about", "assets/a/b.js": "1" };

function touch(folder: string, seconds: number): void {
    for (const name of readdirSync(folder)) {
        const path = join(folder, name);
        if (statSync(path).isDirectory()) touch(path, seconds);
        utimesSync(path, seconds, seconds);
    }
}

function built(name: string, order: string[], seconds: number): string {
    const folder = join(work, name);
    for (const path of order) {
        mkdirSync(join(folder, dirname(path)), { recursive: true });
        writeFileSync(join(folder, path), PAGES[path] ?? "");
    }
    touch(folder, seconds);
    return folder;
}

function archived(folder: string): string {
    const file = `${folder}.tar`;
    const done = spawnSync(process.execPath, [SITE, "archive", folder, file], { encoding: "utf8" });
    assert.equal(done.status, 0, done.stderr);
    return createHash("sha256").update(readFileSync(file)).digest("hex");
}

test("the command writes the same archive for the same files at other times and in another order", () => {
    const paths = Object.keys(PAGES);
    assert.equal(archived(built("first", paths, 1_000_000_000)), archived(built("second", paths.toReversed(), 1_700_000_000)));
});

test("the command says what it needs when the folder or the file is missing", () => {
    const done = spawnSync(process.execPath, [SITE, "archive", work], { encoding: "utf8" });
    assert.equal(done.status, 1);
    assert.match(done.stderr, /archive needs the folder of the built site and the file to write/);
});
