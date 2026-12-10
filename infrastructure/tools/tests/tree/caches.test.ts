// A fresh checkout has no .cache/: the context every OpenTofu command runs in creates the folders the
// [env] of mise.toml names, and no cache folder named there is left out of the list it prepares.
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { parse } from "smol-toml";
import { expect, test } from "vitest";

import { CACHE_VARIABLES } from "../../src/caches.ts";
import { realContext } from "../../src/pipeline/context.ts";

const MISE = join(import.meta.dirname, "..", "..", "..", "mise.toml");

test("a fresh checkout without .cache gets every cache folder before OpenTofu starts", () => {
    const root = mkdtempSync(join(tmpdir(), "caches-"));
    const env = Object.fromEntries(
        CACHE_VARIABLES.map((name) => [name, join(root, ".cache", name)]),
    );
    expect(existsSync(join(root, ".cache"))).toBe(false);
    realContext(root, root, env);
    for (const name of CACHE_VARIABLES)
        expect(existsSync(join(root, ".cache", name))).toBe(true);
});

test("every folder of .cache/ the environment of mise names is one the commands prepare", () => {
    const config = parse(readFileSync(MISE, "utf8")) as {
        env?: Record<string, unknown>;
    };
    const named = Object.entries(config.env ?? {})
        .filter(
            ([, value]) =>
                typeof value === "string" && value.includes("/.cache/"),
        )
        .map(([name]) => name)
        .toSorted();
    expect(named).toEqual([...CACHE_VARIABLES].toSorted());
});
