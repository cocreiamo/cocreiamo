// The paved road of a static site: what the typed command asks of Lighthouse (one run, a pinned
// version) and how a publication uploads (several files at once, nothing live until all are up).

import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { test } from "node:test";

import { LIGHTHOUSE_VERSION, lighthouseArguments } from "../../src/lighthouse.ts";
import { UPLOADS_AT_ONCE, publish } from "../../src/publish.ts";
import type { SiteFile, Store } from "../../src/types.ts";

test("lighthouse runs once, on the folder, with the pinned version", () => {
    const args = lighthouseArguments("_site");
    assert.deepEqual(args.slice(0, 2), ["--yes", `@lhci/cli@${LIGHTHOUSE_VERSION}`]);
    assert.ok(args.includes("autorun"));
    assert.ok(args.includes("--collect.staticDistDir=_site"));
    assert.ok(args.includes("--collect.numberOfRuns=1"));
});

test("lighthouse takes the number of runs when a caller asks for it", () => {
    assert.ok(lighthouseArguments("_site", 3).includes("--collect.numberOfRuns=3"));
    assert.throws(() => lighthouseArguments("_site", 0), /runs/);
});

function slowStore() {
    const puts: string[] = [];
    let open = 0;
    let most = 0;
    const store: Store = {
        async put(key) {
            open += 1;
            most = Math.max(most, open);
            await new Promise((done) => setTimeout(done, 5));
            open -= 1;
            puts.push(key);
        },
        get: async (key) => (key.endsWith("_site.json") ? '{"headers":{}}' : null),
        list: async () => [],
        remove: async () => {},
    };
    return { store, puts, most: () => most };
}

const manyFiles = (count: number): SiteFile[] => [
    { path: "index.html", read: async () => "home" },
    ...Array.from({ length: count }, (_, at) => ({ path: `a/${at}.html`, read: async () => "x" })),
];

test("a publication uploads several files at once, never more than the limit", async () => {
    const { store, most } = slowStore();
    await publish(store, { version: "2026-12-10T10-00-00Z", files: manyFiles(40) });
    assert.ok(most() > 1, "the files went one by one");
    assert.ok(most() <= UPLOADS_AT_ONCE, `${most()} at once, over the limit of ${UPLOADS_AT_ONCE}`);
});

test("the manifest and the pointer come after every file, and a failed file leaves them unwritten", async () => {
    const { store, puts } = slowStore();
    await publish(store, { version: "2026-12-10T10-00-00Z", files: manyFiles(20) });
    assert.deepEqual(
        puts.slice(-2).map((key) => key.split("/").pop()),
        ["_site.json", "current.json"],
    );

    const failing = slowStore();
    const put = failing.store.put;
    failing.store.put = async (key, body, type) => {
        if (key.endsWith("a/7.html")) throw new Error("the bucket refused");
        await put(key, body, type);
    };
    await assert.rejects(publish(failing.store, { version: "2026-12-10T10-00-01Z", files: manyFiles(20) }), /refused/);
    assert.ok(!failing.puts.some((key) => key.endsWith("_site.json") || key.endsWith("current.json")));
});

test("the tools a site job fetches hold the root package.json, so npm ci finds the workspace of its lock", () => {
    const workflow = readFileSync(resolve(import.meta.dirname, "../../../../.github/workflows/site.yml"), "utf8");
    const sparse = [...workflow.matchAll(/sparse-checkout: \|\n((?: {12}.+\n)+)/g)].map((found) =>
        (found[1] ?? "").split("\n").map((line) => line.trim()),
    );
    const tools = sparse.filter((paths) => paths.includes("/package-lock.json"));
    assert.ok(tools.length > 0, "no checkout of the tools fetches the root lock");
    for (const paths of tools)
        assert.ok(paths.includes("/package.json"), `the checkout of the tools lacks /package.json: ${paths.join(" ")}`);
});
