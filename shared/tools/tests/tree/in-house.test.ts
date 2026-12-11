import { existsSync, readdirSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, test } from "vitest";
import { parse } from "jsonc-parser";

import { capture } from "../../../core/src/exec.ts";
import { facts } from "../../../core/src/facts.ts";
import { fitness } from "../../../core/src/testing.ts";
import {
    componentPaths,
    entryFileFaults,
    entryFileOf,
    inHouseFaults,
    type InHouseInput,
} from "../../src/lib/in-house.ts";

const ROOT = resolve(import.meta.dirname, "../..", "..", "..");
const today = new Date().toISOString().slice(0, 10);

const mainOf = (wrangler: string): string => {
    const config = parse(readFileSync(resolve(ROOT, wrangler), "utf8")) as {
        main?: string;
    };
    if (config.main === undefined) throw new Error(`${wrangler}: no main`);
    return `${wrangler.replace(/[^/]+$/, "")}${config.main}`.replace(
        /\/\.\//,
        "/",
    );
};

const entries: Record<string, { verdict: string; next_check?: string }> =
    facts.inHouse;
const tracked = capture("git", ["ls-files"], { cwd: ROOT })
    .split("\n")
    .filter((line) => line !== "");

const real: InHouseInput = {
    found: componentPaths(tracked, mainOf),
    exists: (path) => existsSync(resolve(ROOT, path)),
    entries,
    today,
};

const ENTRIES = resolve(ROOT, "shared/facts/in-house");
const entryFiles: Record<string, string> = Object.fromEntries(
    readdirSync(ENTRIES)
        .filter((name) => name.endsWith(".cue"))
        .map((name) => [name, readFileSync(resolve(ENTRIES, name), "utf8")]),
);

fitness("aRegisterEveryLaneAddsToHoldsOneEntryPerFile", {
    check: entryFileFaults,
    conforming: entryFiles,
    violating: {
        input: {
            "schema.cue": "package inhouse\n",
            "a-x.cue": `package inhouse\n\ninHouse: "a/bin/x.ts": {}\ninHouse: "a/bin/y.ts": {}\n`,
            "a-z.cue": `package inhouse\n\ninHouse: "a/src/bin/w.ts": {}\n`,
        },
        violations: [
            "a-x.cue holds 2 entries, not one",
            "a-z.cue holds the entry of a/src/bin/w.ts, which belongs in a-w.cue",
        ],
    },
});

describe("the folder of in-house entries", () => {
    test("every entry of the facts has its own file", () => {
        expect(
            Object.keys(entries)
                .map(entryFileOf)
                .filter((name) => !(name in entryFiles)),
        ).toEqual([]);
    });
    test("a file name drops the leading dot and the src and bin folders", () => {
        expect(entryFileOf(".github/tools/src/bin/worker-smoke.ts")).toBe(
            "github-tools-worker-smoke.cue",
        );
        expect(entryFileOf("services/sites/src/index.ts")).toBe(
            "services-sites-index.cue",
        );
    });
});

const good: InHouseInput = {
    found: ["a/bin/x.ts"],
    exists: () => true,
    entries: { "a/bin/x.ts": { verdict: "build" } },
    today: "2026-12-10",
};

fitness("everyInHouseComponentIsJustified", {
    check: inHouseFaults,
    conforming: real,
    violating: {
        input: {
            found: ["a/bin/new.ts", "a/bin/x.ts"],
            exists: (path) => path !== "gone.ts",
            entries: {
                "a/bin/x.ts": {
                    verdict: "under-review",
                    next_check: "2026-12-01",
                },
                "gone.ts": { verdict: "build" },
            },
            today: "2026-12-10",
        },
        violations: [
            "a/bin/new.ts is an in-house component with no entry",
            "a/bin/x.ts is under review past its next check 2026-12-01",
            "gone.ts is an entry that points at nothing",
        ],
    },
});

describe("the list of in-house components", () => {
    test("a justified component and an under-review one within its date are no fault", () => {
        expect(inHouseFaults(good)).toEqual([]);
        expect(
            inHouseFaults({
                ...good,
                entries: {
                    "a/bin/x.ts": {
                        verdict: "under-review",
                        next_check: "2026-12-10",
                    },
                },
            }),
        ).toEqual([]);
    });

    test("the scan finds the bin files and the Workers and skips third party", () => {
        expect(
            componentPaths(
                [
                    "a/src/bin/x.ts",
                    "third_party/p/src/bin/y.ts",
                    "a/src/lib/z.ts",
                    "services/w/wrangler.jsonc",
                ],
                () => "services/w/src/index.ts",
            ),
        ).toEqual(["a/src/bin/x.ts", "services/w/src/index.ts"]);
    });

    test("the scan finds the Workers of the monorepo", () => {
        expect(real.found).toContain("services/sites/src/index.ts");
        expect(real.found).toEqual(
            Object.keys(entries)
                .filter(
                    (path) =>
                        /(^|\/)bin\/[^/]+\.ts$/.test(path) ||
                        /^services\/[^/]+\/src\/index\.ts$/.test(path),
                )
                .toSorted(),
        );
    });
});
