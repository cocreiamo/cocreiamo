// The paved road of a static site: how a publication uploads (several files at once, nothing live
// until all are up). What the typed command asks of Lighthouse is in tests/lighthouse.test.ts.

import assert from "node:assert/strict";
import { test } from "node:test";

import { UPLOADS_AT_ONCE, publish } from "../../src/publish.ts";
import type { SiteFile, Store } from "../../src/types.ts";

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
