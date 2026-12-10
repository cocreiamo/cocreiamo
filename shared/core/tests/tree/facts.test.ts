// Contract tests: where generation does not yet reach, the typed fact is compared with the file
// that holds it by hand. The lane that generates the file deletes the test with the hand-written copy.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { parse } from "jsonc-parser";
import { describe, expect, test } from "vitest";

import { facts } from "../../src/facts.ts";

const root = resolve(import.meta.dirname, "../../../..");

describe("the sites of the Worker", () => {
    test("have the buckets and bindings the facts derive", () => {
        const config = parse(
            readFileSync(
                resolve(root, "services/sites/wrangler.jsonc"),
                "utf8",
            ),
        ) as {
            r2_buckets: { binding: string; bucket_name: string }[];
        };
        const expected = Object.values(facts.sites)
            .map((site) => ({
                binding: site.binding,
                bucket_name: site.bucket,
            }))
            .toSorted((a, b) => a.binding.localeCompare(b.binding));
        const actual = [...config.r2_buckets].toSorted((a, b) =>
            a.binding.localeCompare(b.binding),
        );
        expect(actual).toEqual(expected);
    });
});
